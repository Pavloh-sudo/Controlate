//
//  EncabezadoDisponible.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI

struct EncabezadoDisponible: View {
    let disponiblePorDia: Decimal
    let estado: EstadoFinanciero
    let fechaLimite: Date

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    var body: some View {
        VStack(alignment: .leading, spacing: Tema.Espacio.s) {
            Text("Puedes gastar hoy")
                .font(.subheadline)
                .foregroundStyle(Tema.Paleta.tintaSuave)

            // en horizontal o con texto normal caben lado a lado; si no, uno abajo del otro
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Tema.Espacio.l) {
                    monto
                    EtiquetaEstado(estado: estado)
                }
                VStack(alignment: .leading, spacing: Tema.Espacio.s) {
                    monto
                    EtiquetaEstado(estado: estado)
                }
            }

            Text("Cada día hasta el \(fechaLimite.diaYMes)")
                .font(.subheadline)
                .foregroundStyle(Tema.Paleta.tintaSuave)
        }
        .padding(.vertical, Tema.Espacio.s)
        .accessibilityElement(children: .combine)
    }

    private var monto: some View {
        Text(disponiblePorDia.enMoneda())
            .font(.montoGigante)
            .foregroundStyle(Tema.Paleta.tinta)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(reducirMovimiento ? .opacity : .numericText())
            .animation(.default, value: disponiblePorDia)
    }
}

#Preview {
    @Previewable @State var porDia: Decimal = 250

    List {
        EncabezadoDisponible(disponiblePorDia: porDia, estado: porDia > 100 ? .controlado : .cuidado, fechaLimite: .now)
        Button("Gastar $80") { porDia -= 80 }
    }
}

#Preview("Oscuro") {
    List {
        EncabezadoDisponible(disponiblePorDia: 0, estado: .peligro, fechaLimite: .now)
    }
    .preferredColorScheme(.dark)
}

#Preview("Horizontal", traits: .landscapeLeft) {
    List {
        EncabezadoDisponible(disponiblePorDia: 1250.5, estado: .controlado, fechaLimite: .now)
    }
}
