//
//  PasoColchonView.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 28/11/26.
//

import SwiftUI

struct PasoColchonView: View {
    @Binding var configuracion: ConfiguracionInicial

    private var textoMeses: String {
        switch configuracion.mesesColchon {
        case 0: "Sin colchón por ahora"
        case 1: "1 mes de gastos"
        default: "\(configuracion.mesesColchon) meses de gastos"
        }
    }

    var body: some View {
        Section {
            Stepper(value: $configuracion.mesesColchon, in: 0...12) {
                Text(textoMeses)
                    .font(.monto)
            }
        } footer: {
            Text("Te sugerimos 3 meses. Lo verás como una meta y puedes cambiarlo después.")
        }
    }
}

#Preview {
    @Previewable @State var configuracion = ConfiguracionInicial()

    Form {
        PasoColchonView(configuracion: $configuracion)
    }
}
