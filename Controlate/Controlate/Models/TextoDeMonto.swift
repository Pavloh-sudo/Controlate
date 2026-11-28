//
//  TextoDeMonto.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftUI

extension Decimal {
    init?(textoDeMonto: String) {
        var texto = textoDeMonto.trimmingCharacters(in: .whitespacesAndNewlines)
        let comasDeMiles = texto.contains(",") && (texto.contains(".") || texto.filter { $0 == "," }.count > 1)

        if comasDeMiles {
            let agrupado = #"\A[+-]?[0-9]{1,3}(?:,[0-9]{3})+(?:\.[0-9]+)?\z"#
            guard texto.range(of: agrupado, options: .regularExpression) != nil else { return nil }
            texto = texto.replacingOccurrences(of: ",", with: "")
        } else {
            texto = texto.replacingOccurrences(of: ",", with: ".")
        }

        let numero = #"\A[+-]?(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)\z"#
        guard texto.range(of: numero, options: .regularExpression) != nil,
              let monto = Decimal(string: texto, locale: Locale(identifier: "en_US_POSIX")),
              monto >= Decimal(Int.min) / 100, monto <= Decimal(Int.max) / 100 else { return nil }
        self = monto
    }
}

#Preview("Texto de monto") {
    let ejemplos = ["1,250.50", "1250.5", "1250,5", " 80 ", "", "80 pesos"]

    VStack(alignment: .leading) {
        ForEach(ejemplos, id: \.self) { texto in
            let monto = Decimal(textoDeMonto: texto)?.enMoneda() ?? "Inválido"
            Text(verbatim: "«\(texto)» · \(monto)")
                .monospacedDigit()
        }
    }
}
