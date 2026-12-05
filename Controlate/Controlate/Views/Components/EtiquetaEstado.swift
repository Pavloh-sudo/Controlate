//
//  EtiquetaEstado.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI

struct EtiquetaEstado: View {
    let estado: EstadoFinanciero

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    var body: some View {
        // siempre ícono + texto + color, nunca solo el color
        Label(estado.titulo, systemImage: estado.icono)
            .font(.headline)
            .foregroundStyle(estado.color)
            .contentTransition(reducirMovimiento ? .opacity : .symbolEffect(.replace))
            .animation(.default, value: estado)
    }
}

extension EstadoFinanciero {
    var color: Color {
        switch self {
        case .controlado: Tema.Paleta.controlado
        case .cuidado: Tema.Paleta.cuidado
        case .peligro: Tema.Paleta.peligro
        }
    }
}

#Preview {
    @Previewable @State var estado = EstadoFinanciero.controlado

    VStack(spacing: Tema.Espacio.l) {
        EtiquetaEstado(estado: estado)
        Button("Cambiar estado") {
            estado = switch estado {
            case .controlado: .cuidado
            case .cuidado: .peligro
            case .peligro: .controlado
            }
        }
        .buttonStyle(.secundario)
    }
    .padding(Tema.Espacio.l)
}

#Preview("Oscuro") {
    VStack(alignment: .leading, spacing: Tema.Espacio.m) {
        EtiquetaEstado(estado: .controlado)
        EtiquetaEstado(estado: .cuidado)
        EtiquetaEstado(estado: .peligro)
    }
    .padding(Tema.Espacio.l)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Tema.Paleta.fondo)
    .preferredColorScheme(.dark)
}
