//
//  FormularioSuscripcionView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct FormularioSuscripcionView: View {
    private let suscripcion: Suscripcion?

    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    @Query(sort: \Cuenta.nombre) private var todasLasCuentas: [Cuenta]

    @State private var esCargoFijo: Bool
    @State private var nombre: String
    @State private var textoMonto: String
    @State private var moneda: Moneda
    @State private var frecuencia: FrecuenciaCobro
    @State private var proximoCobro: Date
    @State private var diasDeAviso: Int
    @State private var estado: EstadoSuscripcion
    @State private var cuenta: Cuenta?
    @State private var tienePrueba: Bool
    @State private var finPrueba: Date
    @State private var textoEnlace: String
    @State private var guardado = false

    init(suscripcion: Suscripcion? = nil) {
        self.suscripcion = suscripcion
        _esCargoFijo = State(initialValue: suscripcion?.esCargoFijo ?? false)
        _nombre = State(initialValue: suscripcion?.nombre ?? "")
        _textoMonto = State(initialValue: suscripcion.map { "\($0.monto)" } ?? "")
        _moneda = State(initialValue: suscripcion?.moneda ?? .mxn)
        _frecuencia = State(initialValue: suscripcion?.frecuencia ?? .mensual)
        _proximoCobro = State(initialValue: suscripcion?.proximoCobro ?? .now)
        _diasDeAviso = State(initialValue: suscripcion?.diasDeAviso ?? 3)
        _estado = State(initialValue: suscripcion?.estado ?? .activa)
        _cuenta = State(initialValue: suscripcion?.cuenta)
        _tienePrueba = State(initialValue: suscripcion?.finPruebaGratis != nil)
        _finPrueba = State(initialValue: suscripcion?.finPruebaGratis ?? .now)
        _textoEnlace = State(initialValue: suscripcion?.enlaceParaCancelar?.absoluteString ?? "")
    }

    private var cuentasDisponibles: [Cuenta] {
        todasLasCuentas.filter { !$0.archivada || $0 == suscripcion?.cuenta }
    }

    private var monto: Decimal? {
        Decimal(textoDeMonto: textoMonto)
    }

    private var enlace: URL? {
        let limpio = textoEnlace.trimmingCharacters(in: .whitespaces)
        guard !limpio.isEmpty else { return nil }
        return URL(string: limpio.contains("://") ? limpio : "https://" + limpio)
    }

    private var problema: String? {
        if nombre.trimmingCharacters(in: .whitespaces).isEmpty {
            return esCargoFijo ? "Ponle un nombre, por ejemplo Renta" : "Ponle un nombre, por ejemplo Música"
        }
        guard let monto else {
            return textoMonto.isEmpty ? "El monto debe ser mayor a $0" : "Escribe el monto solo con números, por ejemplo 139.00"
        }
        if monto <= 0 { return "El monto debe ser mayor a $0" }
        let hoy = Calendar.current.startOfDay(for: .now)
        if estado == .activa && Calendar.current.startOfDay(for: proximoCobro) < hoy {
            return "La fecha de cobro ya pasó, elige una a futuro"
        }
        if !textoEnlace.trimmingCharacters(in: .whitespaces).isEmpty && enlace == nil {
            return "Revisa el enlace, por ejemplo ejemplo.com/cancelar"
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Tipo", selection: $esCargoFijo) {
                        Text("Suscripción").tag(false)
                        Text("Cargo fijo").tag(true)
                    }
                    .pickerStyle(.segmented)

                    TextField("Nombre · obligatorio", text: $nombre)
                } footer: {
                    Text(esCargoFijo ? "Pagos de la casa, como la renta, la luz o el internet." : "Servicios como música, video o almacenamiento.")
                }

                Section {
                    CampoMonto(titulo: "Monto", texto: $textoMonto, simbolo: moneda == .eur ? "€" : "$")
                    Picker("Moneda", selection: $moneda) {
                        ForEach(Moneda.allCases) { moneda in
                            Text(moneda.nombre).tag(moneda)
                        }
                    }
                    Picker("Se cobra", selection: $frecuencia) {
                        ForEach(FrecuenciaCobro.allCases) { frecuencia in
                            Text(frecuencia.nombre).tag(frecuencia)
                        }
                    }
                    if let monto, monto > 0 {
                        Text("Al año: \((monto * Decimal(frecuencia.vecesAlAno)).enMoneda(moneda))")
                            .font(.monto)
                            .foregroundStyle(Tema.Paleta.tintaSuave)
                    }
                } footer: {
                    if let problema {
                        Text(problema)
                            .foregroundStyle(Tema.Paleta.peligro)
                    }
                }

                Section {
                    DatePicker("Próximo cobro", selection: $proximoCobro, displayedComponents: .date)
                    Stepper(value: $diasDeAviso, in: 0...30) {
                        Text(textoAviso)
                    }
                    Toggle("Tiene prueba gratis", isOn: $tienePrueba)
                    if tienePrueba {
                        DatePicker("Termina la prueba", selection: $finPrueba, displayedComponents: .date)
                    }
                }

                Section {
                    Picker("Se paga con", selection: $cuenta) {
                        Text("Sin cuenta").tag(nil as Cuenta?)
                        ForEach(cuentasDisponibles) { cuenta in
                            Text(cuenta.nombre).tag(Optional(cuenta))
                        }
                    }
                    if suscripcion != nil {
                        Picker("Estado", selection: $estado) {
                            ForEach(EstadoSuscripcion.allCases) { estado in
                                Label(estado.nombre, systemImage: estado.icono).tag(estado)
                            }
                        }
                    }
                    TextField("Enlace para cancelar (opcional)", text: $textoEnlace)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .fondoDePantalla()
            .navigationTitle(titulo)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { cerrar() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar", action: guardar)
                        .disabled(problema != nil)
                }
            }
            .sensoryFeedback(.success, trigger: guardado)
        }
    }

    private var titulo: String {
        switch (suscripcion == nil, esCargoFijo) {
        case (true, false): "Nueva suscripción"
        case (true, true): "Nuevo cargo fijo"
        case (false, false): "Editar suscripción"
        case (false, true): "Editar cargo fijo"
        }
    }

    private var textoAviso: String {
        switch diasDeAviso {
        case 0: "Avisar el mismo día"
        case 1: "Avisar 1 día antes"
        default: "Avisar \(diasDeAviso) días antes"
        }
    }

    private func guardar() {
        guard let monto else { return }
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespaces)
        let fin = tienePrueba ? finPrueba : nil

        if let suscripcion {
            suscripcion.esCargoFijo = esCargoFijo
            suscripcion.nombre = nombreLimpio
            suscripcion.monto = monto
            suscripcion.moneda = moneda
            suscripcion.frecuencia = frecuencia
            suscripcion.proximoCobro = proximoCobro
            suscripcion.diasDeAviso = diasDeAviso
            suscripcion.estado = estado
            suscripcion.cuenta = cuenta
            suscripcion.finPruebaGratis = fin
            suscripcion.enlaceParaCancelar = enlace
        } else {
            contexto.insert(Suscripcion(
                nombre: nombreLimpio,
                monto: monto,
                moneda: moneda,
                frecuencia: frecuencia,
                proximoCobro: proximoCobro,
                diasDeAviso: diasDeAviso,
                estado: estado,
                finPruebaGratis: fin,
                cuenta: cuenta,
                enlaceParaCancelar: enlace,
                esCargoFijo: esCargoFijo
            ))
        }
        try? contexto.save()
        guardado = true
        cerrar()
    }
}

#Preview("Nueva") {
    FormularioSuscripcionView()
        .modelContainer(DatosDeEjemplo.contenedor)
}

#Preview("Editar") {
    let contenedor = DatosDeEjemplo.contenedor
    let suscripcion = try? contenedor.mainContext.fetch(FetchDescriptor<Suscripcion>()).first

    FormularioSuscripcionView(suscripcion: suscripcion)
        .modelContainer(contenedor)
}
