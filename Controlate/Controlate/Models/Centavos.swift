//
//  Centavos.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation

extension Decimal {
    var enCentavos: Int {
        NSDecimalNumber(decimal: redondeadoACentavos * 100).intValue
    }

    var redondeadoACentavos: Decimal {
        var monto = self
        var redondeado = Decimal.zero
        NSDecimalRound(&redondeado, &monto, 2, .plain)
        return redondeado
    }
}
