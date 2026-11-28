//
//  FormularioMovimientoView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct FormularioMovimientoView: View {
    private let movimiento: Movimiento?

    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    @Query(sort: \Cuenta.nombre) private var todasLasCuentas: [Cuenta]
    @Query(sort: \Categoria.nombre) private var categorias: [Categoria]
    @Query(sort: \Movimiento.fecha, order: .reverse) private var recientes: [Movimiento]

    @State private var tipo: TipoMovimiento
    @State private var textoMonto: String
    @State private var fecha: Date
    @State private var cuenta: Cuenta?
    @State private var cuentaDestino: Cuenta?
    @State private var categoria: Categoria?
    @State private var nota: String
    @State private var agregandoCuenta = false
    @State private var guardado = false

    init(movimiento: Movimiento? = nil) {
        self.movimiento = movimiento
        _tipo = State(initialValue: movimiento?.tipo ?? .gasto)
        _textoMonto = State(initialValue: movimiento.map { "\($0.monto)" } ?? "")
        _fecha = State(initialValue: movimiento?.fecha ?? .now)
        _cuenta = State(initialValue: movimiento?.cuenta)
        _cuentaDestino = State(initialValue: movimiento?.cuentaDestino)
        _categoria = State(initialValue: movimiento?.categoria)
        _nota = State(initialValue: movimiento?.nota ?? "")
    }

    // las archivadas no se ofrecen, salvo la que ya tenía el movimiento
    private var cuentasDisponibles: [Cuenta] {
        todasLasCuentas.filter { !$0.archivada || $0 == movimiento?.cuenta || $0 == movimiento?.cuentaDestino }
    }

    private var categoriasDelTipo: [Categoria] {
        categorias.filter { $0.tipo == tipo }
    }

    private var problema: String? {
        guard let monto = Decimal(textoDeMonto: textoMonto) else {
            return textoMonto.isEmpty ? "El monto debe ser mayor a $0" : "Escribe el monto solo con números, por ejemplo 250.00"
        }
        if monto <= 0 { return "El monto debe ser mayor a $0" }
        if cuenta == nil { return "Elige una cuenta" }
        if tipo == .transferencia {
            if cuentaDestino == nil { return "Elige la cuenta de destino" }
            if cuentaDestino == cuenta { return "Elige una cuenta de destino distinta" }
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            Group {
                if cuentasDisponibles.isEmpty {
                    ContentUnavailableView {
                        Label("Primero agrega una cuenta", systemImage: "banknote")
                    } description: {
                        Text("Cada movimiento sale de una cuenta, como tu efectivo o tu tarjeta.")
                    } actions: {
                        Button("Agregar cuenta") { agregandoCuenta = true }
                            .buttonStyle(.principal)
                    }
                } else {
                    formulario
                }
            }
            .fondoDePantalla()
            .navigationTitle(movimiento == nil ? "Nuevo movimiento" : "Editar movimiento")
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
            .sheet(isPresented: $agregandoCuenta) {
                FormularioCuentaView()
            }
            .sensoryFeedback(.success, trigger: guardado)
            .onAppear(perform: elegirSugerencias)
            .onChange(of: cuentasDisponibles.count) { elegirSugerencias() }
            .onChange(of: tipo) {
                if tipo == .transferencia {
                    categoria = nil
                    if cuentaDestino == nil {
                        cuentaDestino = cuentasDisponibles.first { $0 != cuenta }
                    }
                } else if categoria?.tipo != tipo {
                    categoria = ultimaCategoria(de: tipo)
                }
            }
        }
    }

    private var formulario: some View {
        Form {
            Section {
                Picker("Tipo", selection: $tipo) {
                    ForEach(TipoMovimiento.allCases) { tipo in
                        Text(tipo.nombre).tag(tipo)
                    }
                }
                .pickerStyle(.segmented)

                CampoMonto(titulo: "Monto", texto: $textoMonto)
                DatePicker("Fecha", selection: $fecha, displayedComponents: .date)
            } footer: {
                if let problema {
                    Text(problema)
                        .foregroundStyle(Tema.Paleta.peligro)
                }
            }

            Section {
                Picker(tipo == .transferencia ? "Desde" : "Cuenta", selection: $cuenta) {
                    if cuenta == nil {
                        Text("Elige una").tag(nil as Cuenta?)
                    }
                    ForEach(cuentasDisponibles) { cuenta in
                        Text(cuenta.nombre).tag(Optional(cuenta))
                    }
                }

                if tipo == .transferencia {
                    Picker("Hacia", selection: $cuentaDestino) {
                        Text("Elige una").tag(nil as Cuenta?)
                        ForEach(cuentasDisponibles) { cuenta in
                            Text(cuenta.nombre).tag(Optional(cuenta))
                        }
                    }
                } else {
                    Picker("Categoría", selection: $categoria) {
                        Text("Sin categoría").tag(nil as Categoria?)
                        ForEach(categoriasDelTipo) { categoria in
                            Label(categoria.nombre, systemImage: categoria.icono)
                                .tag(Optional(categoria))
                        }
                    }
                }
            }

            Section {
                TextField("Nota (opcional)", text: $nota, axis: .vertical)
            }
        }
    }

    // un movimiento nuevo arranca con la última cuenta y categoría usadas
    private func elegirSugerencias() {
        guard movimiento == nil else { return }
        if cuenta == nil {
            cuenta = recientes.first { $0.cuenta?.archivada == false }?.cuenta ?? cuentasDisponibles.first
        }
        if categoria == nil && tipo != .transferencia {
            categoria = ultimaCategoria(de: tipo)
        }
    }

    private func ultimaCategoria(de tipo: TipoMovimiento) -> Categoria? {
        recientes.first { $0.tipo == tipo && $0.categoria != nil }?.categoria
    }

    private func guardar() {
        guard let monto = Decimal(textoDeMonto: textoMonto) else { return }
        let esTransferencia = tipo == .transferencia
        let notaLimpia = nota.trimmingCharacters(in: .whitespacesAndNewlines)

        if let movimiento {
            movimiento.monto = monto
            movimiento.tipo = tipo
            movimiento.fecha = fecha
            movimiento.cuenta = cuenta
            movimiento.cuentaDestino = esTransferencia ? cuentaDestino : nil
            movimiento.categoria = esTransferencia ? nil : categoria
            movimiento.nota = notaLimpia.isEmpty ? nil : notaLimpia
        } else {
            contexto.insert(Movimiento(
                monto: monto,
                tipo: tipo,
                fecha: fecha,
                cuenta: cuenta,
                cuentaDestino: esTransferencia ? cuentaDestino : nil,
                categoria: esTransferencia ? nil : categoria,
                nota: notaLimpia.isEmpty ? nil : notaLimpia
            ))
        }
        try? contexto.save()
        guardado = true
        cerrar()
    }
}

#Preview("Nuevo") {
    FormularioMovimientoView()
        .modelContainer(DatosDeEjemplo.contenedor)
}

#Preview("Sin cuentas") {
    FormularioMovimientoView()
        .modelContainer(for: [Movimiento.self, Cuenta.self, Categoria.self, Suscripcion.self], inMemory: true)
}
