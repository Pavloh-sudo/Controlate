//
//  ResumenDeEjemplo.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import SwiftData

// solo para los #Preview que reciben el resumen ya calculado
extension ResumenFinanciero {
    @MainActor
    static func deEjemplo(_ contenedor: ModelContainer) -> ResumenFinanciero {
        let contexto = contenedor.mainContext
        return ResumenFinanciero(
            cuentas: (try? contexto.fetch(FetchDescriptor<Cuenta>())) ?? [],
            suscripciones: (try? contexto.fetch(FetchDescriptor<Suscripcion>())) ?? [],
            movimientos: (try? contexto.fetch(FetchDescriptor<Movimiento>())) ?? [],
            metas: (try? contexto.fetch(FetchDescriptor<Meta>())) ?? [],
            perfil: try? contexto.fetch(FetchDescriptor<Perfil>()).first
        )
    }
}
