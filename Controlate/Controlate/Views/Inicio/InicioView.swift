//
//  InicioView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct InicioView: View {
    @Environment(\.modelContext) private var contexto
    @Environment(Navegacion.self) private var navegacion

    @Query(filter: #Predicate<Cuenta> { $0.archivada == false }, sort: \Cuenta.nombre)
    private var cuentas: [Cuenta]
    @Query private var suscripciones: [Suscripcion]
    @Query private var movimientos: [Movimiento]
    @Query private var metas: [Meta]
    @Query private var perfiles: [Perfil]

    @State private var agregando = false
    @State private var editando: Cuenta?
    @State private var porBorrar: Cuenta?
    @State private var confirmandoBorrado = false
    @State private var viendoDesglose = false
    @State private var viendoAjustes = false

    // todo el cálculo vive en ResumenFinanciero; la vista solo lo muestra
    private var resumen: ResumenFinanciero {
        ResumenFinanciero(
            cuentas: cuentas,
            suscripciones: suscripciones,
            movimientos: movimientos,
            metas: metas,
            perfil: perfiles.first
        )
    }

    private var total: Decimal {
        cuentas.reduce(Decimal.zero) { $0 + $1.saldoActual }
    }

    var body: some View {
        let resumen = self.resumen

        NavigationStack {
            Group {
                if cuentas.isEmpty {
                    ContentUnavailableView {
                        Label("Aún no tienes cuentas", systemImage: "banknote")
                    } description: {
                        Text("Aquí verás cuánto puedes gastar hoy. Empieza con tu efectivo o tu tarjeta.")
                    } actions: {
                        Button("Agregar cuenta") { agregando = true }
                            .buttonStyle(.principal)
                    }
                } else {
                    List {
                        Section {
                            EncabezadoDisponible(
                                disponiblePorDia: resumen.disponiblePorDia,
                                estado: resumen.estado,
                                fechaLimite: resumen.fechaLimite
                            )
                            Button("Cómo se calcula", systemImage: "list.number") {
                                viendoDesglose = true
                            }
                        }
                        .filaDeLista()

                        if !resumen.avisos.isEmpty {
                            Section("Avisos") {
                                ForEach(resumen.avisos) { aviso in
                                    FilaAviso(aviso: aviso) {
                                        navegacion.pestana = aviso.destino
                                    }
                                }
                            }
                            .filaDeLista()
                        }

                        Section {
                            ForEach(cuentas) { cuenta in
                                Button {
                                    editando = cuenta
                                } label: {
                                    FilaConMonto(
                                        titulo: cuenta.nombre,
                                        detalle: cuenta.tipo.nombre,
                                        monto: cuenta.saldoActual.enMonedaConSigno,
                                        enPeligro: cuenta.saldoActual < 0
                                    )
                                }
                                .swipeActions {
                                    Button("Borrar", systemImage: "trash") { pedirBorrar(cuenta) }
                                        .tint(.red)
                                }
                            }
                            FilaConMonto(titulo: "Total", monto: total.enMonedaConSigno, enPeligro: total < 0)
                        } header: {
                            Text("Cuentas")
                        } footer: {
                            Text("Saldo inicial más tus ingresos, menos tus gastos y con tus transferencias.")
                        }
                        .filaDeLista()
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Inicio")
            .subtitulo("¿Cómo voy?")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Ajustes", systemImage: "gearshape") { viendoAjustes = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Agregar cuenta", systemImage: "plus") { agregando = true }
                }
            }
            .sheet(isPresented: $agregando) {
                FormularioCuentaView()
            }
            .sheet(item: $editando) { cuenta in
                FormularioCuentaView(cuenta: cuenta)
            }
            .sheet(isPresented: $viendoDesglose) {
                DesgloseView(resumen: resumen)
            }
            .sheet(isPresented: $viendoAjustes) {
                if let perfil = perfiles.first {
                    AjustesView(perfil: perfil)
                }
            }
            .confirmationDialog(
                "¿Qué hacemos con esta cuenta?",
                isPresented: $confirmandoBorrado,
                titleVisibility: .visible,
                presenting: porBorrar
            ) { cuenta in
                Button("Borrar cuenta y \(textoMovimientos(de: cuenta))", role: .destructive) {
                    contexto.delete(cuenta)
                }
                Button("Archivar") {
                    cuenta.archivada = true
                }
                Button("Cancelar", role: .cancel) {}
            } message: { cuenta in
                Text("\(cuenta.nombre) tiene \(textoMovimientos(de: cuenta)). Si la archivas, deja de aparecer y conservas su historial.")
            }
        }
    }

    private func cantidadDeMovimientos(de cuenta: Cuenta) -> Int {
        cuenta.movimientos.count + cuenta.transferenciasRecibidas.count
    }

    private func textoMovimientos(de cuenta: Cuenta) -> String {
        let cantidad = cantidadDeMovimientos(de: cuenta)
        return cantidad == 1 ? "1 movimiento" : "\(cantidad) movimientos"
    }

    private func pedirBorrar(_ cuenta: Cuenta) {
        if cantidadDeMovimientos(de: cuenta) == 0 {
            contexto.delete(cuenta)
        } else {
            porBorrar = cuenta
            confirmandoBorrado = true
        }
    }
}

#Preview("Vacío") {
    InicioView()
        .modelContainer(for: [Cuenta.self, Movimiento.self, Categoria.self, Suscripcion.self, Meta.self, Perfil.self], inMemory: true)
        .environment(Navegacion())
}

#Preview("Con datos") {
    InicioView()
        .modelContainer(DatosDeEjemplo.contenedor)
        .environment(Navegacion())
}

#Preview("Horizontal", traits: .landscapeLeft) {
    InicioView()
        .modelContainer(DatosDeEjemplo.contenedor)
        .environment(Navegacion())
}
