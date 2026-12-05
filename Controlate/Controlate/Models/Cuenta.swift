//
//  Cuenta.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Cuenta {
    var nombre: String
    private(set) var tipoValor: String
    private(set) var saldoInicialCentavos: Int
    var archivada: Bool

    @Relationship(deleteRule: .cascade, inverse: \Movimiento.cuenta)
    var movimientos: [Movimiento] = []

    @Relationship(deleteRule: .cascade, inverse: \Movimiento.cuentaDestino)
    var transferenciasRecibidas: [Movimiento] = []

    @Relationship(deleteRule: .nullify, inverse: \Suscripcion.cuenta)
    var suscripciones: [Suscripcion] = []

    init(nombre: String, tipo: TipoCuenta, saldoInicial: Decimal = .zero, archivada: Bool = false) {
        self.nombre = nombre
        tipoValor = tipo.rawValue
        saldoInicialCentavos = saldoInicial.enCentavos
        self.archivada = archivada
    }
}

extension Cuenta {
    var tipo: TipoCuenta {
        get { TipoCuenta(rawValue: tipoValor) ?? .efectivo }
        set { tipoValor = newValue.rawValue }
    }

    var saldoInicial: Decimal {
        get { Decimal(saldoInicialCentavos) / 100 }
        set { saldoInicialCentavos = newValue.enCentavos }
    }

    var saldoActual: Decimal {
        let saldo = movimientos.reduce(saldoInicialCentavos) { saldo, movimiento in
            switch movimiento.tipo {
            case .ingreso: saldo + movimiento.montoCentavos
            case .gasto, .transferencia: saldo - movimiento.montoCentavos
            }
        }
        let entradas = transferenciasRecibidas.reduce(0) { total, movimiento in
            movimiento.tipo == .transferencia ? total + movimiento.montoCentavos : total
        }
        return Decimal(saldo + entradas) / 100
    }
}
