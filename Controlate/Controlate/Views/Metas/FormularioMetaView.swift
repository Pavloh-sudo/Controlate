//
//  FormularioMetaView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct FormularioMetaView: View {
    private let meta: Meta?

    @Environment(\.modelContext) private var contexto
    @Environment(\.dismiss) private var cerrar

    @State private var nombre: String
    @State private var textoObjetivo: String
    @State private var textoAportado: String
    @State private var tieneFecha: Bool
    @State private var fechaLimite: Date
    @State private var esColchon: Bool
    @State private var guardado = false

    init(meta: Meta? = nil) {
        self.meta = meta
        _nombre = State(initialValue: meta?.nombre ?? "")
        _textoObjetivo = State(initialValue: meta.map { "\($0.objetivo)" } ?? "")
        _textoAportado = State(initialValue: meta.map { "\($0.aportado)" } ?? "")
        _tieneFecha = State(initialValue: meta?.fechaLimite != nil)
        _fechaLimite = State(initialValue: meta?.fechaLimite ?? .now)
        _esColchon = State(initialValue: meta?.esColchon ?? false)
    }

    private var problema: String? {
        if nombre.trimmingCharacters(in: .whitespaces).isEmpty {
            return "Ponle un nombre, por ejemplo Viaje"
        }
        guard let objetivo = Decimal(textoDeMonto: textoObjetivo) else {
            return textoObjetivo.isEmpty ? "El objetivo debe ser mayor a $0" : "Escribe el objetivo solo con números, por ejemplo 8000.00"
        }
        if objetivo <= 0 { return "El objetivo debe ser mayor a $0" }
        if !textoAportado.isEmpty && Decimal(textoDeMonto: textoAportado) == nil {
            return "Escribe lo aportado solo con números, por ejemplo 500.00"
        }
        return nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nombre · obligatorio", text: $nombre)
                    CampoMonto(titulo: "Objetivo", texto: $textoObjetivo)
                    CampoMonto(titulo: "Llevas aportado", texto: $textoAportado, obligatorio: false)
                } footer: {
                    if let problema {
                        Text(problema)
                            .foregroundStyle(Tema.Paleta.peligro)
                    }
                }

                Section {
                    Toggle("Tiene fecha límite", isOn: $tieneFecha)
                    if tieneFecha {
                        DatePicker("Fecha límite", selection: $fechaLimite, displayedComponents: .date)
                    }
                }

                Section {
                    Toggle("Es mi colchón", isOn: $esColchon)
                } footer: {
                    Text("El colchón es dinero apartado para imprevistos. Solo hay uno: si marcas esta meta, la anterior deja de serlo.")
                }
            }
            .fondoDePantalla()
            .navigationTitle(meta == nil ? "Nueva meta" : "Editar meta")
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
        guard let objetivo = Decimal(textoDeMonto: textoObjetivo) else { return }
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespaces)
        let aportado = Decimal(textoDeMonto: textoAportado) ?? 0
        let fecha = tieneFecha ? fechaLimite : nil

        let destino: Meta
        if let meta {
            meta.nombre = nombreLimpio
            meta.objetivo = objetivo
            meta.aportado = aportado
            meta.fechaLimite = fecha
            destino = meta
        } else {
            destino = Meta(nombre: nombreLimpio, objetivo: objetivo, aportado: aportado, fechaLimite: fecha)
            contexto.insert(destino)
        }

        if esColchon {
            destino.marcarComoColchon()
        } else {
            destino.esColchon = false
        }
        try? contexto.save()
        guardado = true
        cerrar()
    }
}

#Preview("Nueva") {
    FormularioMetaView()
        .modelContainer(for: [Meta.self], inMemory: true)
}

#Preview("Editar") {
    let contenedor = DatosDeEjemplo.contenedor
    let meta = try? contenedor.mainContext.fetch(FetchDescriptor<Meta>()).first

    FormularioMetaView(meta: meta)
        .modelContainer(contenedor)
}
