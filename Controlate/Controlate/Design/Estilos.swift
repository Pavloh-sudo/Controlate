//
//  Estilos.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct BotonPrincipal: ButtonStyle {
    @Environment(\.isEnabled) private var habilitado
    @Environment(\.colorScheme) private var esquema

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(colorTexto)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Tema.Espacio.m)
            .padding(.horizontal, Tema.Espacio.l)
            .background(habilitado ? Tema.Paleta.acento : Tema.Paleta.separador,
                        in: .rect(cornerRadius: Tema.Radio.boton))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }

    // el blanco sobre el acento oscuro no da contraste
    private var colorTexto: Color {
        if !habilitado { return Tema.Paleta.tintaSuave }
        return esquema == .dark ? Tema.Paleta.fondo : .white
    }
}

struct BotonSecundario: ButtonStyle {
    @Environment(\.isEnabled) private var habilitado

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(habilitado ? Tema.Paleta.acento : Tema.Paleta.tintaSuave)
            .frame(maxWidth: .infinity)
            .padding(.vertical, Tema.Espacio.m)
            .padding(.horizontal, Tema.Espacio.l)
            .contentShape(.rect)
            .opacity(configuration.isPressed ? 0.5 : 1)
    }
}

extension View {
    // fondo cálido de la paleta en lugar del gris del sistema
    func fondoDePantalla() -> some View {
        scrollContentBackground(.hidden)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Tema.Paleta.fondo)
    }

    func filaDeLista() -> some View {
        listRowBackground(Tema.Paleta.superficie)
            .listRowSeparatorTint(Tema.Paleta.separador)
    }

    // el subtítulo en la barra solo existe desde iOS 26
    @ViewBuilder
    func subtitulo(_ texto: String) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26, *) {
            navigationSubtitle(texto)
        } else {
            self
        }
        #else
        self
        #endif
    }
}

extension ButtonStyle where Self == BotonPrincipal {
    @MainActor static var principal: BotonPrincipal { BotonPrincipal() }
}

extension ButtonStyle where Self == BotonSecundario {
    @MainActor static var secundario: BotonSecundario { BotonSecundario() }
}

#Preview {
    VStack(spacing: 0) {
        ForEach(ColorScheme.allCases, id: \.self) { esquema in
            VStack(spacing: Tema.Espacio.m) {
                Button("Guardar") {}
                    .buttonStyle(.principal)
                Button("Guardar") {}
                    .buttonStyle(.principal)
                    .disabled(true)
                Button("Ahora no") {}
                    .buttonStyle(.secundario)
                Button("Ahora no") {}
                    .buttonStyle(.secundario)
                    .disabled(true)
            }
            .padding(Tema.Espacio.l)
            .frame(maxHeight: .infinity)
            .background(Tema.Paleta.fondo)
            .environment(\.colorScheme, esquema)
        }
    }
}
