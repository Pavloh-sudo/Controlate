//
//  DatosIniciales.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftData

@MainActor
enum DatosIniciales {
    static func crearContenedor(enMemoria: Bool = false) throws -> ModelContainer {
        let esquema = Schema([
            Perfil.self,
            Cuenta.self,
            Categoria.self,
            Movimiento.self,
            Suscripcion.self,
            Meta.self
        ])
        let configuracion = ModelConfiguration(
            schema: esquema,
            isStoredInMemoryOnly: enMemoria,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: esquema, configurations: [configuracion])
    }

    static func prepararSiHaceFalta(_ contenedor: ModelContainer) throws {
        let contexto = ModelContext(contenedor)
        guard try contexto.fetchCount(FetchDescriptor<Perfil>()) == 0 else { return }

        let categorias: [(nombre: String, icono: String, tipo: TipoMovimiento)] = [
            ("Comida", "fork.knife", .gasto),
            ("Súper", "cart", .gasto),
            ("Transporte", "bus", .gasto),
            ("Casa", "house", .gasto),
            ("Servicios", "bolt", .gasto),
            ("Salud", "heart", .gasto),
            ("Entretenimiento", "popcorn", .gasto),
            ("Ropa", "tshirt", .gasto),
            ("Educación", "graduationcap", .gasto),
            ("Otros", "ellipsis.circle", .gasto),
            ("Sueldo", "briefcase", .ingreso),
            ("Extra", "plus.circle", .ingreso)
        ]

        contexto.insert(Perfil())
        for categoria in categorias {
            contexto.insert(Categoria(nombre: categoria.nombre, icono: categoria.icono, tipo: categoria.tipo))
        }
        try contexto.save()
    }
}
