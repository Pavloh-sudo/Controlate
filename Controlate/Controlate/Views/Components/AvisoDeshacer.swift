//
//  AvisoDeshacer.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct AvisoDeshacer: View {
    let mensaje: String
    let alDeshacer: () -> Void
    let alTerminar: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reducirMovimiento

    var body: some View {
        HStack(spacing: Tema.Espacio.m) {
            Text(mensaje)
                .foregroundStyle(Tema.Paleta.tinta)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button("Deshacer", action: alDeshacer)
                .font(.body.weight(.semibold))
                .foregroundStyle(Tema.Paleta.acento)
        }
        .padding(Tema.Espacio.l)
        .background(Tema.Paleta.superficie, in: .rect(cornerRadius: Tema.Radio.tarjeta))
        .overlay {
            RoundedRectangle(cornerRadius: Tema.Radio.tarjeta)
                .stroke(Tema.Paleta.separador)
        }
        .padding(.horizontal, Tema.Espacio.l)
        .padding(.bottom, Tema.Espacio.s)
        // con Reduce Motion solo aparece y desaparece, sin deslizarse
        .transition(reducirMovimiento ? AnyTransition.opacity : .move(edge: .bottom).combined(with: .opacity))
        .task {
            AccessibilityNotification.Announcement(mensaje).post()
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            withAnimation { alTerminar() }
        }
    }
}

#Preview {
    @Previewable @State var visible = true

    VStack {
        Spacer()
        Button("Mostrar otra vez") {
            withAnimation { visible = true }
        }
        Spacer()
        if visible {
            AvisoDeshacer(mensaje: "Movimiento borrado") {
                withAnimation { visible = false }
            } alTerminar: {
                visible = false
            }
        }
    }
    .background(Tema.Paleta.fondo)
}
