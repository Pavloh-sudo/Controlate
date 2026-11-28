//
//  CargoInicial.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

struct CargoInicial: Identifiable {
    let id = UUID()
    var nombre: String
    var monto: Decimal
    var frecuencia: FrecuenciaCobro
    var proximoCobro: Date
    var esCargoFijo: Bool
}
