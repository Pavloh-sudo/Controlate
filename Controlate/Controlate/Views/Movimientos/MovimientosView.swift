//
//  MovimientosView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct MovimientosView: View {
    @Query(sort: \Movimiento.fecha, order: .reverse)
    private var movimientos: [Movimiento]

    var body: some View {
        NavigationStack {
            Group {
                if movimientos.isEmpty {
                    ContentUnavailableView(
                        "Sin movimientos",
                        systemImage: "list.bullet.rectangle",
                        description: Text("Aquí aparece cada gasto, ingreso y transferencia, del más reciente al más antiguo.")
                    )
                } else {
                    List {
                        ForEach(movimientos) { movimiento in
                            FilaConMonto(
                                titulo: movimiento.categoria?.nombre ?? movimiento.tipo.nombre,
                                detalle: movimiento.fecha.formatted(
                                    .dateTime.day().month(.wide).locale(Locale(identifier: "es_MX"))
                                ),
                                monto: montoConSigno(de: movimiento)
                            )
                        }
                        .filaDeLista()
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Movimientos")
            .navigationSubtitle("¿En qué se fue?")
        }
    }

    private func montoConSigno(de movimiento: Movimiento) -> String {
        let monto = movimiento.monto.enMoneda()
        return movimiento.tipo == .ingreso ? "+" + monto : monto
    }
}

#Preview("Vacío") {
    MovimientosView()
        .modelContainer(for: [Movimiento.self, Cuenta.self, Categoria.self, Suscripcion.self], inMemory: true)
}

#Preview("Con datos") {
    MovimientosView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
