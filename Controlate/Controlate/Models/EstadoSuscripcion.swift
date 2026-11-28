//
//  EstadoSuscripcion.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

enum EstadoSuscripcion: String, CaseIterable, Identifiable {
    case activa
    case pausada
    case cancelada
}

extension EstadoSuscripcion {
    var id: Self { self }

    var nombre: String {
        switch self {
        case .activa: "Activa"
        case .pausada: "Pausada"
        case .cancelada: "Cancelada"
        }
    }

    var icono: String {
        switch self {
        case .activa: "checkmark.circle"
        case .pausada: "pause.circle"
        case .cancelada: "xmark.circle"
        }
    }
}
