//
//  ConfiguracionInicial.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

struct ConfiguracionInicial {
    var nombreCuenta = ""
    var tipoCuenta: TipoCuenta = .debito
    var saldoActual: Decimal = 0
    var frecuenciaIngreso: FrecuenciaIngreso = .quincenal
    var montoIngreso: Decimal? = nil
    var proximoIngreso: Date? = nil
    var cargos: [CargoInicial] = []
    var mesesColchon = 3

    func guardar(en contexto: ModelContext, perfil: Perfil, pasosCompletos: Int) {
        if pasosCompletos >= 1 {
            let nombre = nombreCuenta.trimmingCharacters(in: .whitespacesAndNewlines)
            if !nombre.isEmpty {
                contexto.insert(Cuenta(nombre: nombre, tipo: tipoCuenta, saldoInicial: saldoActual))
            }
        }

        if pasosCompletos >= 2 {
            perfil.frecuenciaIngreso = frecuenciaIngreso
            perfil.montoIngreso = montoIngreso ?? .zero
            perfil.proximoIngreso = proximoIngreso
        }

        var gastoAnual: Decimal = .zero
        if pasosCompletos >= 3 {
            for cargo in cargos {
                let suscripcion = Suscripcion(
                    nombre: cargo.nombre,
                    monto: cargo.monto,
                    frecuencia: cargo.frecuencia,
                    proximoCobro: cargo.proximoCobro,
                    diasDeAviso: 3,
                    esCargoFijo: cargo.esCargoFijo
                )
                contexto.insert(suscripcion)
                gastoAnual += suscripcion.costoAnual
            }
        }

        if pasosCompletos >= 4 {
            perfil.metaColchonMeses = mesesColchon
            if mesesColchon > 0 {
                let baseAnual = gastoAnual == 0 ? perfil.montoIngreso * Decimal(ingresosAlAno) : gastoAnual
                let objetivo = baseAnual * Decimal(mesesColchon) / 12
                let meta = Meta(nombre: "Colchón", objetivo: objetivo)
                contexto.insert(meta)
                meta.marcarComoColchon()
            }
        }

        perfil.onboardingTerminado = true
        do {
            try contexto.save()
        } catch {
            contexto.rollback()
        }
    }
}

private extension ConfiguracionInicial {
    var ingresosAlAno: Int {
        switch frecuenciaIngreso {
        case .semanal: 52
        case .quincenal: 24
        case .mensual, .variable: 12
        }
    }
}
