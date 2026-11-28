//
//  SuscripcionesView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct SuscripcionesView: View {
    @Environment(\.modelContext) private var contexto

    @Query(sort: \Suscripcion.proximoCobro)
    private var todas: [Suscripcion]

    @State private var agregando = false
    @State private var editando: Suscripcion?

    private var suscripciones: [Suscripcion] {
        todas.filter { !$0.esCargoFijo }
    }

    private var cargosFijos: [Suscripcion] {
        todas.filter { $0.esCargoFijo }
    }

    var body: some View {
        NavigationStack {
            Group {
                if todas.isEmpty {
                    ContentUnavailableView {
                        Label("Aún no tienes suscripciones", systemImage: "calendar.badge.clock")
                    } description: {
                        Text("Registra tus suscripciones y cargos fijos, como la renta o la luz, y te avisamos antes de cada cobro.")
                    } actions: {
                        Button("Agregar suscripción") { agregando = true }
                            .buttonStyle(.principal)
                    }
                } else {
                    List {
                        if !suscripciones.isEmpty {
                            Section("Suscripciones") {
                                ForEach(suscripciones) { suscripcion in
                                    fila(de: suscripcion)
                                }
                                .filaDeLista()
                            }
                        }
                        if !cargosFijos.isEmpty {
                            Section("Cargos fijos") {
                                ForEach(cargosFijos) { cargo in
                                    fila(de: cargo)
                                }
                                .filaDeLista()
                            }
                        }
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Suscripciones")
            .subtitulo("¿Qué me cobran?")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Agregar suscripción", systemImage: "plus") { agregando = true }
                }
            }
            .sheet(isPresented: $agregando) {
                FormularioSuscripcionView()
            }
            .sheet(item: $editando) { suscripcion in
                FormularioSuscripcionView(suscripcion: suscripcion)
            }
        }
    }

    private func fila(de suscripcion: Suscripcion) -> some View {
        let fecha = suscripcion.proximoCobro.formatted(
            .dateTime.day().month(.wide).locale(Locale(identifier: "es_MX"))
        )
        let detalle = suscripcion.estado == .activa ? "Próximo cobro: \(fecha)" : suscripcion.estado.nombre

        return Button {
            editando = suscripcion
        } label: {
            FilaConMonto(
                titulo: suscripcion.nombre,
                detalle: detalle,
                monto: suscripcion.monto.enMoneda(suscripcion.moneda)
            )
        }
        .swipeActions {
            Button("Borrar", systemImage: "trash", role: .destructive) {
                contexto.delete(suscripcion)
            }
        }
    }
}

#Preview("Vacío") {
    SuscripcionesView()
        .modelContainer(for: [Suscripcion.self, Cuenta.self, Movimiento.self, Categoria.self], inMemory: true)
}

#Preview("Con datos") {
    SuscripcionesView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
