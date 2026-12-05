//
//  Formato.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftUI

extension Decimal {
    // el negativo lleva el signo menos tipográfico, no el guion
    var enMonedaConSigno: String {
        self < 0 ? "−" + (-self).enMoneda() : enMoneda()
    }
}

extension Date {
    // "15 de diciembre"
    var diaYMes: String {
        formatted(.dateTime.day().month(.wide).locale(Locale(identifier: "es_MX")))
    }
}
