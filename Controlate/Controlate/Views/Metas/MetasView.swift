//
//  MetasView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

struct MetasView: View {
    @Query(sort: \Meta.nombre)
    private var metas: [Meta]

    var body: some View {
        NavigationStack {
            Group {
                if metas.isEmpty {
                    ContentUnavailableView(
                        "Aún no tienes metas",
                        systemImage: "flag",
                        description: Text("Aparta dinero para algo que quieres o arma tu colchón para imprevistos.")
                    )
                } else {
                    List {
                        ForEach(metas) { meta in
                            VStack(alignment: .leading, spacing: Tema.Espacio.s) {
                                Text(meta.nombre)
                                ProgressView(value: avance(de: meta))
                                Text("\(meta.aportado.enMoneda()) de \(meta.objetivo.enMoneda())")
                                    .font(.monto)
                                    .foregroundStyle(Tema.Paleta.tintaSuave)
                            }
                            .padding(.vertical, Tema.Espacio.xs)
                            .accessibilityElement(children: .combine)
                        }
                        .filaDeLista()
                    }
                }
            }
            .fondoDePantalla()
            .navigationTitle("Metas")
            .navigationSubtitle("¿Para qué ahorro?")
        }
    }

    // solo para la barra; el dinero se sigue manejando en Decimal
    private func avance(de meta: Meta) -> Double {
        guard meta.objetivo > 0 else { return 0 }
        return NSDecimalNumber(decimal: min(meta.aportado / meta.objetivo, 1)).doubleValue
    }
}

#Preview("Vacío") {
    MetasView()
        .modelContainer(for: [Meta.self], inMemory: true)
}

#Preview("Con datos") {
    MetasView()
        .modelContainer(DatosDeEjemplo.contenedor)
}
