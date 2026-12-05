//
//  DatosDeEjemplo.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData
import SwiftUI

@MainActor
enum DatosDeEjemplo {
    static var contenedor: ModelContainer {
        do {
            let contenedor = try DatosIniciales.crearContenedor(enMemoria: true)
            try DatosIniciales.prepararSiHaceFalta(contenedor)
            try insertarEjemplos(en: contenedor.mainContext)
            return contenedor
        } catch {
            fatalError("No se pudieron cargar los datos de ejemplo. \(error)")
        }
    }

    private static func insertarEjemplos(en contexto: ModelContext) throws {
        let calendario = Calendar.current
        let hoy = calendario.startOfDay(for: .now)
        let manana = calendario.date(byAdding: .day, value: 1, to: hoy) ?? hoy
        let enTresDias = calendario.date(byAdding: .day, value: 3, to: hoy) ?? hoy
        let proximaSemana = calendario.date(byAdding: .day, value: 7, to: hoy) ?? hoy
        let proximoIngreso = calendario.date(byAdding: .day, value: 10, to: hoy) ?? hoy

        if let perfil = try contexto.fetch(FetchDescriptor<Perfil>()).first {
            perfil.frecuenciaIngreso = .quincenal
            perfil.montoIngreso = 6000
            perfil.proximoIngreso = proximoIngreso
            perfil.metaColchonMeses = 3
            perfil.onboardingTerminado = true
        }

        let efectivo = Cuenta(nombre: "Efectivo", tipo: .efectivo, saldoInicial: 500)
        let debito = Cuenta(nombre: "Débito", tipo: .debito)
        contexto.insert(efectivo)
        contexto.insert(debito)
        contexto.insert(Cuenta(nombre: "Ahorro", tipo: .ahorro, saldoInicial: 3000))
        contexto.insert(Cuenta(nombre: "Tarjeta", tipo: .credito, saldoInicial: -2000))

        let categorias = try contexto.fetch(FetchDescriptor<Categoria>())
        contexto.insert(Movimiento(
            monto: 250,
            tipo: .gasto,
            fecha: hoy,
            cuenta: efectivo,
            categoria: categorias.first { $0.nombre == "Comida" }
        ))
        contexto.insert(Movimiento(
            monto: 750,
            tipo: .gasto,
            fecha: hoy,
            cuenta: debito,
            categoria: categorias.first { $0.nombre == "Súper" }
        ))
        contexto.insert(Movimiento(
            monto: 6000,
            tipo: .ingreso,
            fecha: hoy,
            cuenta: debito,
            categoria: categorias.first { $0.nombre == "Sueldo" }
        ))
        contexto.insert(Movimiento(
            monto: 250,
            tipo: .transferencia,
            fecha: hoy,
            cuenta: debito,
            cuentaDestino: efectivo
        ))

        contexto.insert(Suscripcion(
            nombre: "Música",
            monto: 300,
            frecuencia: .mensual,
            proximoCobro: enTresDias,
            diasDeAviso: 3,
            cuenta: debito
        ))
        contexto.insert(Suscripcion(
            nombre: "Video",
            monto: 200,
            frecuencia: .mensual,
            proximoCobro: manana,
            diasDeAviso: 0,
            finPruebaGratis: manana,
            cuenta: debito
        ))
        contexto.insert(Suscripcion(
            nombre: "Renta",
            monto: 3000,
            frecuencia: .mensual,
            proximoCobro: proximaSemana,
            diasDeAviso: 5,
            cuenta: debito,
            esCargoFijo: true
        ))
        contexto.insert(Suscripcion(
            nombre: "Gimnasio",
            monto: 400,
            frecuencia: .mensual,
            proximoCobro: manana,
            diasDeAviso: 3,
            estado: .pausada,
            cuenta: debito
        ))

        let colchon = Meta(nombre: "Colchón", objetivo: 3000, aportado: 500)
        contexto.insert(colchon)
        contexto.insert(Meta(nombre: "Viaje", objetivo: 8000, aportado: 1800))
        colchon.marcarComoColchon()

        try contexto.save()
    }
}

#Preview("Datos de ejemplo") {
    let contenedor = DatosDeEjemplo.contenedor
    let contexto = contenedor.mainContext

    if let cuentas = try? contexto.fetchCount(FetchDescriptor<Cuenta>()),
       let movimientos = try? contexto.fetchCount(FetchDescriptor<Movimiento>()),
       let suscripciones = try? contexto.fetchCount(FetchDescriptor<Suscripcion>()),
       let metas = try? contexto.fetchCount(FetchDescriptor<Meta>()) {
        VStack(alignment: .leading) {
            Text("Cuentas: \(cuentas)")
            Text("Movimientos: \(movimientos)")
            Text("Suscripciones y cargos fijos: \(suscripciones)")
            Text("Metas: \(metas)")
        }
        .modelContainer(contenedor)
    } else {
        Text("No se pudieron cargar los datos de ejemplo.")
    }
}
