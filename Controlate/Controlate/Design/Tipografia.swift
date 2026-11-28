//
//  Tipografia.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

extension Font {
    // tamaño fijo a propósito: es el único número protagonista
    static let montoGigante = Font.system(size: 64, weight: .light).monospacedDigit()
    static let monto = Font.body.monospacedDigit()
}

#Preview {
    VStack(alignment: .leading, spacing: Tema.Espacio.l) {
        VStack(alignment: .leading, spacing: Tema.Espacio.xs) {
            Text("Te quedan para hoy")
                .font(.subheadline)
                .foregroundStyle(Tema.Paleta.tintaSuave)
            Text("$420.00")
                .font(.montoGigante)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }

        VStack(spacing: Tema.Espacio.s) {
            HStack {
                Text("Súper")
                Spacer()
                Text("$1,111.10")
                    .font(.monto)
            }
            HStack {
                Text("Transporte")
                Spacer()
                Text("$888.80")
                    .font(.monto)
            }
            HStack {
                Text("Sueldo")
                Spacer()
                Text("+$9,000.00")
                    .font(.monto)
            }
        }
    }
    .foregroundStyle(Tema.Paleta.tinta)
    .padding(Tema.Espacio.l)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .background(Tema.Paleta.fondo)
    .dynamicTypeSize(.accessibility5)
}
