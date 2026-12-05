//
//  Navegacion.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import Observation

enum Pestana: Hashable {
    case inicio, movimientos, futuro, suscripciones, metas
}

@MainActor
@Observable
final class Navegacion {
    var pestana: Pestana = .inicio
}
