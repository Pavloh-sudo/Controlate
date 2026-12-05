//
//  FormatoDecimal.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

extension Decimal {
    func enMoneda() -> String {
        let estilo = Decimal.FormatStyle.Currency(code: "MXN")
            .locale(Locale(identifier: "es_MX"))
            .precision(.fractionLength(2))
        return formatted(estilo)
    }
}
