//
//  Tema.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

enum Tema {

    enum Espacio {
        static let xs: CGFloat = 4
        static let s: CGFloat = 8
        static let m: CGFloat = 12
        static let l: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radio {
        static let boton: CGFloat = 14
        static let tarjeta: CGFloat = 16
    }

    // Los valores claro y oscuro viven en Assets
    enum Paleta {
        static let fondo = Color(.fondo)
        static let superficie = Color(.superficie)
        static let tinta = Color(.tinta)
        static let tintaSuave = Color(.tintaSuave)
        static let separador = Color(.separador)
        static let acento = Color(.acento)
        static let controlado = Color(.controlado)
        static let cuidado = Color(.cuidado) // solo texto e íconos
        static let cuidadoRelleno = Color(.cuidadoRelleno)
        static let peligro = Color(.peligro)
    }

}
