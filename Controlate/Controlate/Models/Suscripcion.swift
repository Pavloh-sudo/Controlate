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

    var frecuencia: FrecuenciaCobro {
        get { FrecuenciaCobro(rawValue: frecuenciaValor) ?? .mensual }
        set { frecuenciaValor = newValue.rawValue }
    }

    var estado: EstadoSuscripcion {
        get { EstadoSuscripcion(rawValue: estadoValor) ?? .activa }
        set { estadoValor = newValue.rawValue }
    }

    var huellaDeAviso: String {
        let fin = finPruebaGratis.map { String($0.timeIntervalSinceReferenceDate) } ?? ""
        return "\(nombre)|\(montoCentavos)|\(estadoValor)|\(frecuenciaValor)|\(proximoCobro.timeIntervalSinceReferenceDate)|\(diasDeAviso)|\(fin)"
    }

    func siguienteCobro(desde hoy: Date = .now) -> Date {
        let calendario = Calendar.current
        let inicioDeHoy = calendario.startOfDay(for: hoy)
        var fecha = calendario.startOfDay(for: proximoCobro)
        let diaHabitual = calendario.component(.day, from: fecha)
        while fecha < inicioDeHoy {
            guard let siguiente = frecuencia.fechaSiguiente(a: fecha, diaHabitual: diaHabitual, calendario: calendario),
                  siguiente > fecha else { break }
            fecha = calendario.startOfDay(for: siguiente)
        }
        return fecha
    }
}
