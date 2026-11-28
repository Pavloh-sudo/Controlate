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
        let hoy = Date.now
        let manana = Calendar.current.date(byAdding: .day, value: 1, to: hoy) ?? hoy
        let proximaSemana = Calendar.current.date(byAdding: .day, value: 7, to: hoy) ?? hoy

        let efectivo = Cuenta(nombre: "Efectivo", tipo: .efectivo, saldoInicial: 1200)
        let debito = Cuenta(nombre: "Débito", tipo: .debito, saldoInicial: 8500)
        contexto.insert(efectivo)
        contexto.insert(debito)

        let categorias = try contexto.fetch(FetchDescriptor<Categoria>())
        contexto.insert(Movimiento(
            monto: 250,
            tipo: .gasto,
            fecha: hoy,
            cuenta: efectivo,
            categoria: categorias.first { $0.nombre == "Comida" }
        ))
        contexto.insert(Movimiento(
            monto: 9500,
            tipo: .ingreso,
            fecha: hoy,
            cuenta: debito,
            categoria: categorias.first { $0.nombre == "Sueldo" }
        ))
        contexto.insert(Movimiento(
            monto: 300,
            tipo: .transferencia,
            fecha: hoy,
            cuenta: debito,
            cuentaDestino: efectivo
        ))

        contexto.insert(Suscripcion(
            nombre: "Música",
            monto: Decimal(12990) / 100,
            frecuencia: .mensual,
            proximoCobro: proximaSemana,
            diasDeAviso: 3,
            finPruebaGratis: manana,
            cuenta: debito
        ))
        contexto.insert(Suscripcion(
            nombre: "Renta",
            monto: 5200,
            frecuencia: .mensual,
            proximoCobro: proximaSemana,
            diasDeAviso: 5,
            cuenta: debito,
            esCargoFijo: true
        ))

        let colchon = Meta(nombre: "Colchón", objetivo: 20000, aportado: 4500)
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
