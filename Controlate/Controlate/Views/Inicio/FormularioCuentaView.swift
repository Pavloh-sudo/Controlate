//
//  FormularioCuentaView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct FormularioCuentaView: View {
    private let cuenta: Cuenta?

    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    @State private var nombre: String
    @State private var tipo: TipoCuenta
    @State private var textoSaldo: String
    @State private var guardado = false

    init(cuenta: Cuenta? = nil) {
        self.cuenta = cuenta
        _nombre = State(initialValue: cuenta?.nombre ?? "")
        _tipo = State(initialValue: cuenta?.tipo ?? .debito)
        // en crédito se captura lo que se debe, en positivo
        if let cuenta {
            let saldo = cuenta.tipo == .credito ? -cuenta.saldoInicial : cuenta.saldoInicial
            _textoSaldo = State(initialValue: "\(saldo)")
        } else {
            _textoSaldo = State(initialValue: "")
        }
    }

    private var problema: String? {
        if nombre.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Ponle un nombre, por ejemplo Débito"
        }
        if !textoSaldo.isEmpty && Decimal(textoDeMonto: textoSaldo) == nil {
            return tipo == .credito ? "Escribe lo que debes solo con números, por ejemplo 2000.00" : "Escribe el saldo solo con números, por ejemplo 1250.50"
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nombre · obligatorio", text: $nombre)
                    Picker("Tipo", selection: $tipo) {
                        ForEach(TipoCuenta.allCases) { tipo in
                            Label(tipo.nombre, systemImage: tipo.icono)
                                .tag(tipo)
                        }
                    }
                    CampoMonto(titulo: tipo == .credito ? "Lo que debes" : "Saldo inicial", texto: $textoSaldo, obligatorio: false)
                } footer: {
                    if let problema {
                        Text(problema)
                            .foregroundStyle(Tema.Paleta.peligro)
                    } else {
                        Text(tipo == .credito ? "Lo que debías en la tarjeta cuando empezaste a registrarla. Se resta de tu total." : "Lo que tenía la cuenta cuando empezaste a registrarla.")
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle(cuenta == nil ? "Nueva cuenta" : "Editar cuenta")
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

    private func guardar() {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespaces)
        let monto = Decimal(textoDeMonto: textoSaldo) ?? 0
        let saldo = tipo == .credito ? -monto : monto

        if let cuenta {
            cuenta.nombre = nombreLimpio
            cuenta.tipo = tipo
            cuenta.saldoInicial = saldo
        } else {
            contexto.insert(Cuenta(nombre: nombreLimpio, tipo: tipo, saldoInicial: saldo))
        }
        try? contexto.save()
        guardado = true
        cerrar()
    }
}

#Preview("Nueva") {
    FormularioCuentaView()
        .modelContainer(for: [Cuenta.self, Movimiento.self, Categoria.self, Suscripcion.self], inMemory: true)
}

#Preview("Editar") {
    let contenedor = DatosDeEjemplo.contenedor
    let cuenta = try? contenedor.mainContext.fetch(FetchDescriptor<Cuenta>()).first

    FormularioCuentaView(cuenta: cuenta)
        .modelContainer(contenedor)
}
