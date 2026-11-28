//
//  CampoMonto.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct CampoMonto: View {
    let titulo: String
    @Binding var texto: String
    var obligatorio = true
    var simbolo = "$"

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.Espacio.xs) {
            Text(obligatorio ? "\(titulo) · obligatorio" : titulo)
                .font(.subheadline)
                .foregroundStyle(Tema.Paleta.tintaSuave)
                .accessibilityHidden(true)

            HStack(spacing: Tema.Espacio.xs) {
                Text(simbolo)
                    .foregroundStyle(Tema.Paleta.tintaSuave)
                    .accessibilityHidden(true)
                TextField("250.00", text: $texto)
                    .keyboardType(.decimalPad)
                    .accessibilityLabel(obligatorio ? "\(titulo), obligatorio" : titulo)
                    .accessibilityHint("Por ejemplo 250.00")
            }
            .font(.title3.monospacedDigit())
        }
        .padding(.vertical, Tema.Espacio.xs)
    }
}

#Preview {
    @Previewable @State var monto = ""
    @Previewable @State var saldo = "1,250.50"

    Form {
        CampoMonto(titulo: "Monto", texto: $monto)
        CampoMonto(titulo: "Saldo inicial", texto: $saldo, obligatorio: false)
    }
    .dynamicTypeSize(.accessibility3)
}
