//
//  ControlateApp.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI
import SwiftData

@main
struct ControlateApp: App {
    private let contenedor: ModelContainer
    @State private var navegacion = Navegacion()

    init() {
        do {
            let contenedor = try DatosIniciales.crearContenedor()
            try DatosIniciales.prepararSiHaceFalta(contenedor)
            self.contenedor = contenedor
        } catch {
            fatalError("No se pudieron preparar los datos de la app. \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RaizView()
                .environment(navegacion)
        }
        .modelContainer(contenedor)
    }
}
