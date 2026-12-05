//
//  FilaAviso.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI

struct FilaAviso: View {
    let aviso: Aviso
    let alTocar: () -> Void

    var body: some View {
        Button(action: alTocar) {
            HStack(spacing: Tema.Espacio.m) {
                Image(systemName: aviso.tipo.icono)
                    .foregroundStyle(aviso.tipo.color)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: Tema.Espacio.xs) {
                    Text(aviso.titulo)
                        .foregroundStyle(Tema.Paleta.tinta)
                    Text(aviso.detalle)
                        .font(.subheadline)
                        .foregroundStyle(Tema.Paleta.tintaSuave)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Image(systemName: "chevron.forward")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Tema.Paleta.tintaSuave)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension TipoAviso {
    var icono: String {
        switch self {
        case .peligro: "xmark.octagon.fill"
        case .cuidado: "exclamationmark.triangle.fill"
        case .info: "info.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .peligro: Tema.Paleta.peligro
        case .cuidado: Tema.Paleta.cuidado
        case .info: Tema.Paleta.acento
        }
    }
}

#Preview {
    List {
        FilaAviso(aviso: Aviso(tipo: .peligro, titulo: "No te alcanza para lo que viene", detalle: "Te faltan $850.00 antes de tu próximo ingreso", destino: .futuro)) {}
        FilaAviso(aviso: Aviso(tipo: .cuidado, titulo: "Tu prueba de Música termina mañana", detalle: "Cancélala si no la vas a usar", destino: .suscripciones)) {}
        FilaAviso(aviso: Aviso(tipo: .info, titulo: "Renta se cobra en 3 días", detalle: "$5,200.00 el 8 de diciembre", destino: .suscripciones)) {}
    }
}

#Preview("Oscuro y horizontal", traits: .landscapeLeft) {
    List {
        FilaAviso(aviso: Aviso(tipo: .info, titulo: "Tu colchón cubre 0.5 meses", detalle: "Tu meta es de 3 meses", destino: .metas)) {}
    }
    .preferredColorScheme(.dark)
}
