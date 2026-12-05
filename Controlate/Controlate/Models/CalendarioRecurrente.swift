//
//  CalendarioRecurrente.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import Foundation

extension Calendar {
    func fechaRecurrente(sumando componente: Component, cantidad: Int, a fecha: Date, diaHabitual: Int) -> Date? {
        guard let siguiente = date(byAdding: componente, value: cantidad, to: fecha) else { return nil }
        guard componente == .month || componente == .year,
              let diasDelMes = range(of: .day, in: .month, for: siguiente) else { return siguiente }

        // si el mes es corto, el siguiente periodo conserva el día original
        let dia = min(diaHabitual, diasDelMes.upperBound - 1)
        return date(byAdding: .day, value: dia - component(.day, from: siguiente), to: siguiente)
    }
}
