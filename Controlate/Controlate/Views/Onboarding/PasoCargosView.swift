//
//  PasoCargosView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct PasoCargosView: View {
    @Binding var configuracion: ConfiguracionInicial

    @State private var agregando = false

    var body: some View {
        Section {
            ForEach(configuracion.cargos) { cargo in
                FilaConMonto(
                    titulo: cargo.nombre,
                    detalle: detalle(de: cargo),
                    monto: cargo.monto.enMoneda()
                )
            }
            .onDelete { configuracion.cargos.remove(atOffsets: $0) }

            Button("Agregar cargo", systemImage: "plus") { agregando = true }
                .sheet(isPresented: $agregando) {
                    FormularioCargoView { cargo in
                        configuracion.cargos.append(cargo)
                    }
                }
        } footer: {
            if !configuracion.cargos.isEmpty {
                Text("Desliza un cargo a la izquierda para quitarlo.")
            }
        }
    }

    private func detalle(de cargo: CargoInicial) -> String {
        let fecha = cargo.proximoCobro.formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "es_MX")))
        return "\(cargo.frecuencia.nombre) · \(fecha)"
    }
}

#Preview {
    @Previewable @State var configuracion = ConfiguracionInicial()

    Form {
        PasoCargosView(configuracion: $configuracion)
    }
}
