//
//  FormatoDecimal.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftUI

extension Decimal {
    func enMoneda(_ moneda: Moneda = .mxn) -> String {
        let estilo = Decimal.FormatStyle.Currency(code: moneda.rawValue)
            .locale(Locale(identifier: "es_MX"))
            .precision(.fractionLength(2))
        return formatted(estilo)
    }
}

#Preview("Montos en pesos") {
    let diezCentavos = Decimal(10) / 100
    let veinteCentavos = Decimal(20) / 100
    let monto = Decimal(123450) / 100

    VStack {
        Text(verbatim: (diezCentavos + veinteCentavos).enMoneda())
            .monospacedDigit()
        Text(verbatim: monto.enMoneda())
            .monospacedDigit()
    }
}
