//
//  FormularioCargoView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

// versión corta para el onboarding: no guarda nada, solo regresa el cargo
struct FormularioCargoView: View {
    let alGuardar: (CargoInicial) -> Void

    @Environment(\.dismiss) private var cerrar

    @State private var esCargoFijo = true
    @State private var nombre = ""
    @State private var textoMonto = ""
    @State private var frecuencia: FrecuenciaCobro = .mensual
    @State private var proximoCobro = Calendar.current.startOfDay(for: .now)

    private var problema: String? {
        if nombre.trimmingCharacters(in: .whitespaces).isEmpty {
            return esCargoFijo ? "Ponle un nombre, por ejemplo Renta" : "Ponle un nombre, por ejemplo Música"
        }
        guard let monto = Decimal(textoDeMonto: textoMonto) else {
            return textoMonto.isEmpty ? "El monto debe ser mayor a $0" : "Escribe el monto solo con números, por ejemplo 5200.00"
        }
        if monto <= 0 { return "El monto debe ser mayor a $0" }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Tipo", selection: $esCargoFijo) {
                        Text("Cargo fijo").tag(true)
                        Text("Suscripción").tag(false)
                    }
                    .pickerStyle(.segmented)

                    TextField("Nombre · obligatorio", text: $nombre)
                    CampoMonto(titulo: "Monto", texto: $textoMonto)
                    Picker("Se cobra", selection: $frecuencia) {
                        ForEach(FrecuenciaCobro.allCases) { frecuencia in
                            Text(frecuencia.nombre).tag(frecuencia)
                        }
                    }
                    DatePicker(
                        "Próximo cobro",
                        selection: $proximoCobro,
                        in: Calendar.current.startOfDay(for: .now)...,
                        displayedComponents: .date
                    )
                } footer: {
                    if let problema {
                        Text(problema)
                            .foregroundStyle(Tema.Paleta.peligro)
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle(esCargoFijo ? "Nuevo cargo fijo" : "Nueva suscripción")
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
        }
    }

    private func guardar() {
        guard let monto = Decimal(textoDeMonto: textoMonto) else { return }
        alGuardar(CargoInicial(
            nombre: nombre.trimmingCharacters(in: .whitespaces),
            monto: monto,
            frecuencia: frecuencia,
            proximoCobro: proximoCobro,
            esCargoFijo: esCargoFijo
        ))
        cerrar()
    }
}

#Preview {
    FormularioCargoView { _ in }
}
