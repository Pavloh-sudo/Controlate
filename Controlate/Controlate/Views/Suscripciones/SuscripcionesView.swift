//
//  SuscripcionesView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct SuscripcionesView: View {
    @Query(sort: \Suscripcion.proximoCobro)
    private var todas: [Suscripcion]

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
                    ContentUnavailableView(
                        "Aún no tienes suscripciones",
                        systemImage: "calendar.badge.clock",
                        description: Text("Registra tus suscripciones y cargos fijos, como la renta o la luz, y te avisamos antes de cada cobro.")
                    )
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
            .navigationSubtitle("¿Qué me cobran?")
        }
    }

    private func fila(de suscripcion: Suscripcion) -> some View {
        let fecha = suscripcion.proximoCobro.formatted(
            .dateTime.day().month(.wide).locale(Locale(identifier: "es_MX"))
        )
        let detalle = suscripcion.estado == .activa ? "Próximo cobro: \(fecha)" : suscripcion.estado.nombre

        return FilaConMonto(
            titulo: suscripcion.nombre,
            detalle: detalle,
            monto: suscripcion.monto.enMoneda(suscripcion.moneda)
        )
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
