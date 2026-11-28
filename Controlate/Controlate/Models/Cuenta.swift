//
//  Cuenta.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData
import SwiftUI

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

#Preview("Saldo actual de una cuenta") {
    let saldo: Decimal? = {
        guard let contenedor = try? DatosIniciales.crearContenedor(enMemoria: true) else { return nil }
        let contexto = contenedor.mainContext
        let cuenta = Cuenta(nombre: "Débito", tipo: .debito, saldoInicial: 1000)
        let efectivo = Cuenta(nombre: "Efectivo", tipo: .efectivo)
        contexto.insert(cuenta)
        contexto.insert(efectivo)
        contexto.insert(Movimiento(monto: 500, tipo: .ingreso, cuenta: cuenta))
        contexto.insert(Movimiento(monto: Decimal(25050) / 100, tipo: .gasto, cuenta: cuenta))
        contexto.insert(Movimiento(monto: 100, tipo: .transferencia, cuenta: cuenta, cuentaDestino: efectivo))
        return cuenta.saldoActual
    }()

    Text(verbatim: saldo?.enMoneda() ?? "El ejemplo de saldo no está disponible.")
        .monospacedDigit()
}
