//
//  MovimientosView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct MovimientosView: View {
    @Environment(\.modelContext) private var contexto

    @Query(sort: \Movimiento.fecha, order: .reverse)
    private var movimientos: [Movimiento]

    @State private var agregando = false
    @State private var editando: Movimiento?
    @State private var borrado: CopiaMovimiento?

    var body: some View {
        NavigationStack {
            Group {
                if movimientos.isEmpty {
                    ContentUnavailableView {
                        Label("Sin movimientos", systemImage: "list.bullet.rectangle")
                    } description: {
                        Text("Aquí aparece cada gasto, ingreso y transferencia, del más reciente al más antiguo.")
                    } actions: {
                        Button("Registrar movimiento") { agregando = true }
                            .buttonStyle(.principal)
                    }
                } else {
                    List {
                        ForEach(movimientos) { movimiento in
                            Button {
                                editando = movimiento
                            } label: {
                                FilaConMonto(
                                    titulo: movimiento.categoria?.nombre ?? movimiento.tipo.nombre,
                                    detalle: movimiento.fecha.formatted(
                                        .dateTime.day().month(.wide).locale(Locale(identifier: "es_MX"))
                                    ),
                                    monto: montoConSigno(de: movimiento)
                                )
                            }
                            .swipeActions {
                                Button("Borrar", systemImage: "trash", role: .destructive) {
                                    borrar(movimiento)
                                }
                            }
                        }
                        .filaDeLista()
                    }
                }
            }
            .fondoDePantalla()
            .safeAreaInset(edge: .bottom) {
                if let borrado {
                    AvisoDeshacer(mensaje: "Movimiento borrado") {
                        deshacer(borrado)
                    } alTerminar: {
                        self.borrado = nil
                    }
                    .id(borrado.id)
                }
            }
            .navigationTitle("Movimientos")
            .subtitulo("¿En qué se fue?")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Registrar movimiento", systemImage: "plus") { agregando = true }
                }
            }
            .sheet(isPresented: $agregando) {
                FormularioMovimientoView()
            }
            .sheet(item: $editando) { movimiento in
                FormularioMovimientoView(movimiento: movimiento)
            }
        }
    }

    private func montoConSigno(de movimiento: Movimiento) -> String {
        let monto = movimiento.monto.enMoneda()
        return movimiento.tipo == .ingreso ? "+" + monto : monto
    }

    private func borrar(_ movimiento: Movimiento) {
        let copia = CopiaMovimiento(
            monto: movimiento.monto,
            tipo: movimiento.tipo,
            fecha: movimiento.fecha,
            cuenta: movimiento.cuenta,
            cuentaDestino: movimiento.cuentaDestino,
            categoria: movimiento.categoria,
            nota: movimiento.nota
        )
        contexto.delete(movimiento)
        withAnimation { borrado = copia }
    }

    // se crea de nuevo con los mismos datos
    private func deshacer(_ copia: CopiaMovimiento) {
        contexto.insert(Movimiento(
            monto: copia.monto,
            tipo: copia.tipo,
            fecha: copia.fecha,
            cuenta: copia.cuenta,
            cuentaDestino: copia.cuentaDestino,
            categoria: copia.categoria,
            nota: copia.nota
        ))
        withAnimation { borrado = nil }
    }
}

private struct CopiaMovimiento: Identifiable {
    let id = UUID()
    let monto: Decimal
    let tipo: TipoMovimiento
    let fecha: Date
    let cuenta: Cuenta?
    let cuentaDestino: Cuenta?
    let categoria: Categoria?
    let nota: String?
}

#Preview("Vacío") {
    MovimientosView()
        .modelContainer(for: [Movimiento.self, Cuenta.self, Categoria.self, Suscripcion.self], inMemory: true)
}

#Preview("Con datos") {
    MovimientosView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
