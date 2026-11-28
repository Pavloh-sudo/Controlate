//
//  Centavos.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

extension Decimal {
    var enCentavos: Int {
        var monto = self
        var redondeado = Decimal.zero
        NSDecimalRound(&redondeado, &monto, 2, .plain)
        return NSDecimalNumber(decimal: redondeado * 100).intValue
    }
}
