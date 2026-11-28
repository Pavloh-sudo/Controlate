//
//  FilaConMonto.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct FilaConMonto: View {
    let titulo: String
    var detalle: String? = nil
    let monto: String
    var enPeligro = false

    @Environment(\.dynamicTypeSize) private var tamanoTexto

    var body: some View {
        // con texto muy grande el monto baja a su propia línea
        let disposicion = tamanoTexto.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Tema.Espacio.xs))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Tema.Espacio.m))

        disposicion {
            VStack(alignment: .leading, spacing: Tema.Espacio.xs) {
                Text(titulo)
                    .foregroundStyle(Tema.Paleta.tinta)
                if let detalle {
                    Text(detalle)
                        .font(.subheadline)
                        .foregroundStyle(Tema.Paleta.tintaSuave)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Text(monto)
                .font(.monto)
                .foregroundStyle(enPeligro ? Tema.Paleta.peligro : Tema.Paleta.tinta)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        FilaConMonto(titulo: "Comida", detalle: "28 de noviembre", monto: "$250.00")
        FilaConMonto(titulo: "Sueldo", detalle: "28 de noviembre", monto: "+$9,500.00")
        FilaConMonto(titulo: "Crédito", monto: "−$2,000.00", enPeligro: true)
    }
}
