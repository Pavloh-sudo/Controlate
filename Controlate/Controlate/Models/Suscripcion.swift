//
//  Suscripcion.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Suscripcion {
    var nombre: String
    private(set) var montoCentavos: Int
    private(set) var monedaValor: String
    private(set) var frecuenciaValor: String
    var proximoCobro: Date
    var diasDeAviso: Int
    private(set) var estadoValor: String
    var finPruebaGratis: Date?
    var cuenta: Cuenta?
    var enlaceParaCancelar: URL?
    var esCargoFijo: Bool

    init(
        nombre: String,
        monto: Decimal,
        moneda: Moneda = .mxn,
        frecuencia: FrecuenciaCobro,
        proximoCobro: Date,
        diasDeAviso: Int,
        estado: EstadoSuscripcion = .activa,
        finPruebaGratis: Date? = nil,
        cuenta: Cuenta? = nil,
        enlaceParaCancelar: URL? = nil,
        esCargoFijo: Bool = false
    ) {
        self.nombre = nombre
        montoCentavos = monto.enCentavos
        monedaValor = moneda.rawValue
        frecuenciaValor = frecuencia.rawValue
        self.proximoCobro = proximoCobro
        self.diasDeAviso = diasDeAviso
        estadoValor = estado.rawValue
        self.finPruebaGratis = finPruebaGratis
        self.cuenta = cuenta
        self.enlaceParaCancelar = enlaceParaCancelar
        self.esCargoFijo = esCargoFijo
    }
}

extension Suscripcion {
    var monto: Decimal {
        get { Decimal(montoCentavos) / 100 }
        set { montoCentavos = newValue.enCentavos }
    }

    var costoAnual: Decimal {
        monto * Decimal(frecuencia.vecesAlAno)
    }

    var moneda: Moneda {
        get { Moneda(rawValue: monedaValor) ?? .mxn }
        set { monedaValor = newValue.rawValue }
    }

    var frecuencia: FrecuenciaCobro {
        get { FrecuenciaCobro(rawValue: frecuenciaValor) ?? .mensual }
        set { frecuenciaValor = newValue.rawValue }
    }

    var estado: EstadoSuscripcion {
        get { EstadoSuscripcion(rawValue: estadoValor) ?? .activa }
        set { estadoValor = newValue.rawValue }
    }
}
