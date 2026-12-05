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
        saldoInicialCentavos = (tipo == .credito ? -abs(saldoInicial) : saldoInicial).enCentavos
        self.archivada = archivada
    }
}

extension Cuenta {
    var tipo: TipoCuenta {
        get { TipoCuenta(rawValue: tipoValor) ?? .efectivo }
        set { tipoValor = newValue.rawValue }
    }

    var saldoInicial: Decimal {
        get {
            let saldo = Decimal(saldoInicialCentavos) / 100
            return tipo == .credito ? -abs(saldo) : saldo
        }
        set { saldoInicialCentavos = (tipo == .credito ? -abs(newValue) : newValue).enCentavos }
    }

    var saldoActual: Decimal {
        let saldo = movimientos.reduce(saldoInicial) { saldo, movimiento in
            switch movimiento.tipo {
            case .ingreso: saldo + movimiento.monto
            case .gasto, .transferencia: saldo - movimiento.monto
            }
        }
        let entradas = transferenciasRecibidas.reduce(Decimal.zero) { total, movimiento in
            movimiento.tipo == .transferencia ? total + movimiento.monto : total
        }
        return saldo + entradas
    }
}
