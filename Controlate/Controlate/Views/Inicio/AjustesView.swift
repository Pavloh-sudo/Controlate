//
//  AjustesView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI
import SwiftData

struct AjustesView: View {
    // se edita el perfil directo para que Inicio cambie al momento
    @Bindable var perfil: Perfil

    @Environment(\.dismiss) private var cerrar
    @Environment(\.scenePhase) private var fase

    @Query private var suscripciones: [Suscripcion]

    @State private var textoMonto: String
    @State private var conoceFecha: Bool
    @State private var avisosActivos: Bool?
    @State private var viendoGuia = false

    init(perfil: Perfil) {
        _perfil = Bindable(perfil)
        _textoMonto = State(initialValue: perfil.montoIngreso > 0 ? "\(perfil.montoIngreso)" : "")
        _conoceFecha = State(initialValue: perfil.proximoIngreso != nil)
    }

    private var textoMeses: String {
        switch perfil.metaColchonMeses {
        case 0: "Sin colchón"
        case 1: "1 mes de gastos"
        default: "\(perfil.metaColchonMeses) meses de gastos"
        }
    }

    // si la fecha guardada ya pasó, se muestra el siguiente pago sin reescribirla
    private var fechaDePago: Binding<Date> {
        Binding {
            let guardada = perfil.proximoIngreso ?? .now
            return guardada < Calendar.current.startOfDay(for: .now) ? perfil.siguienteIngreso() ?? guardada : guardada
        } set: {
            perfil.proximoIngreso = $0
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Cada cuánto", selection: $perfil.frecuenciaIngreso) {
                        ForEach(FrecuenciaIngreso.allCases) { frecuencia in
                            Text(frecuencia.nombre).tag(frecuencia)
                        }
                    }
                    CampoMonto(titulo: "Monto habitual", texto: $textoMonto, obligatorio: false)
                    // con ingreso variable Inicio cuenta hasta fin de mes, no hace falta fecha
                    if perfil.frecuenciaIngreso != .variable {
                        Toggle("Sé cuándo me pagan", isOn: $conoceFecha)
                        if perfil.proximoIngreso != nil {
                            DatePicker("Próximo pago", selection: fechaDePago, displayedComponents: .date)
                        }
                    }
                } header: {
                    Text("Tu ingreso")
                } footer: {
                    if !textoMonto.isEmpty && Decimal(textoDeMonto: textoMonto) == nil {
                        Text("Escribe el monto solo con números, por ejemplo 9000.00")
                            .foregroundStyle(Tema.Paleta.peligro)
                    } else {
                        Text("Sin fecha, Inicio reparte tu dinero hasta fin de mes.")
                    }
                }

                Section {
                    Stepper(value: $perfil.metaColchonMeses, in: 0...12) {
                        Text(textoMeses)
                    }
                } header: {
                    Text("Colchón")
                } footer: {
                    Text("Cuántos meses de gastos quieres tener apartados para imprevistos.")
                }

                Section {
                    if let avisosActivos {
                        if avisosActivos {
                            Label("Avisos activos", systemImage: "bell")
                        } else {
                            Label("Avisos apagados", systemImage: "bell.slash")
                            Button("Activar avisos", action: activarAvisos)
                        }
                    } else {
                        Text("Revisando…")
                            .foregroundStyle(Tema.Paleta.tintaSuave)
                    }
                } header: {
                    Text("Avisos")
                } footer: {
                    if avisosActivos == false {
                        Text("Si no se activan, ve a Configuración > Contrólate > Notificaciones.")
                    } else {
                        Text("Te avisamos a las 10:00 antes de cada cobro y un día antes de que termine una prueba gratis.")
                    }
                }

                Section("Ayuda") {
                    DisclosureGroup("¿Qué es lo que puedo gastar hoy?") {
                        respuesta("Es lo que tienes en efectivo y débito, menos lo que se te cobra antes de tu próximo ingreso, repartido entre los días que faltan.")
                    }
                    DisclosureGroup("¿Qué es el colchón?") {
                        respuesta("Dinero apartado para imprevistos. Se mide en cuántos meses de gastos te cubriría.")
                    }
                    DisclosureGroup("¿Cómo funcionan los avisos?") {
                        respuesta("Te llega una notificación a las 10:00 los días que elegiste antes de cada cobro, y un día antes de que termine una prueba gratis.")
                    }
                    DisclosureGroup("¿Dónde se guardan mis datos?") {
                        respuesta("Solo en tu iPhone. La app no se conecta a tu banco ni manda tus datos a ningún lado.")
                    }
                    Button("Ver la guía otra vez") { viendoGuia = true }
                    if let enlace = URL(string: "https://github.com/Pavloh-sudo/Controlate/issues") {
                        Link("Reportar un problema", destination: enlace)
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Ajustes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Listo") { cerrar() }
                }
            }
            .sheet(isPresented: $viendoGuia) {
                GuiaView()
            }
            .onChange(of: conoceFecha) {
                perfil.proximoIngreso = conoceFecha ? Calendar.current.startOfDay(for: .now) : nil
            }
            .onChange(of: textoMonto) {
                if textoMonto.isEmpty {
                    perfil.montoIngreso = 0
                } else if let monto = Decimal(textoDeMonto: textoMonto) {
                    perfil.montoIngreso = monto
                }
            }
            .task {
                avisosActivos = await Notificaciones.estanActivas()
            }
            // al volver de Configuración puede haber cambiado el permiso
            .onChange(of: fase) {
                if fase == .active {
                    Task { avisosActivos = await Notificaciones.estanActivas() }
                }
            }
        }
    }

    private func respuesta(_ texto: String) -> some View {
        Text(texto)
            .font(.subheadline)
            .foregroundStyle(Tema.Paleta.tintaSuave)
    }

    private func activarAvisos() {
        Task {
            let activos = await Notificaciones.pedirPermiso()
            avisosActivos = activos
            if activos {
                await Notificaciones.programar(para: suscripciones)
            }
        }
    }
}

#Preview {
    let contenedor = DatosDeEjemplo.contenedor
    let perfil = try? contenedor.mainContext.fetch(FetchDescriptor<Perfil>()).first

    if let perfil {
        AjustesView(perfil: perfil)
            .modelContainer(contenedor)
    }
}

#Preview("Horizontal", traits: .landscapeLeft) {
    let contenedor = DatosDeEjemplo.contenedor
    let perfil = try? contenedor.mainContext.fetch(FetchDescriptor<Perfil>()).first

    if let perfil {
        AjustesView(perfil: perfil)
            .modelContainer(contenedor)
    }
}
