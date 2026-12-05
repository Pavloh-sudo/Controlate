//
//  Meta.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Meta {
    var nombre: String
    private(set) var objetivoCentavos: Int
    private(set) var aportadoCentavos: Int
    var fechaLimite: Date?
    var esColchon: Bool = false

    init(
        nombre: String,
        objetivo: Decimal,
        aportado: Decimal = .zero,
        fechaLimite: Date? = nil
    ) {
        self.nombre = nombre
        objetivoCentavos = objetivo.enCentavos
        aportadoCentavos = max(.zero, aportado).enCentavos
        self.fechaLimite = fechaLimite
    }

    func marcarComoColchon() {
        if let contexto = modelContext {
            let consulta = FetchDescriptor<Meta>(predicate: #Predicate { $0.esColchon })
            guard let metas = try? contexto.fetch(consulta) else { return }
            for meta in metas where meta !== self {
                meta.esColchon = false
            }
        }
        esColchon = true
    }
}

extension Meta {
    var objetivo: Decimal {
        get { Decimal(objetivoCentavos) / 100 }
        set { objetivoCentavos = newValue.enCentavos }
    }

    var aportado: Decimal {
        get { Decimal(max(0, aportadoCentavos)) / 100 }
        set { aportadoCentavos = max(.zero, newValue).enCentavos }
    }
}
