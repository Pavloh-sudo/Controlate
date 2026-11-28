//
//  FuturoView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct FuturoView: View {
    @Query(sort: \Suscripcion.proximoCobro)
    private var suscripciones: [Suscripcion]

    private var activas: [Suscripcion] {
        suscripciones.filter { $0.estado == .activa }
    }

    var body: some View {
        NavigationStack {
            Group {
                if activas.isEmpty {
                    ContentUnavailableView(
                        "Nada por venir",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Aquí verás los cobros que se acercan, para que ninguno te tome por sorpresa.")
                    )
                } else {
                    List {
                        Section("Próximos cobros") {
                            ForEach(activas) { suscripcion in
                                FilaConMonto(
                                    titulo: suscripcion.nombre,
                                    detalle: suscripcion.proximoCobro.formatted(
                                        .dateTime.day().month(.wide).locale(Locale(identifier: "es_MX"))
                                    ),
                                    monto: suscripcion.monto.enMoneda(suscripcion.moneda)
                                )
                            }
                            .filaDeLista()
                        }
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Futuro")
            .navigationSubtitle("¿Qué viene?")
        }
    }
}

#Preview("Vacío") {
    FuturoView()
        .modelContainer(for: [Suscripcion.self, Cuenta.self, Movimiento.self, Categoria.self], inMemory: true)
}

#Preview("Con datos") {
    FuturoView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
