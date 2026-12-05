//
//  ResumenFinanciero.swift
//  Controlate
//
//  Created by Juan Pablo Gonzalez Hernandez on 05/12/26.
//

import Foundation

struct CobroPendiente: Identifiable {
    let id = UUID()
    let nombre: String
    let monto: Decimal
    let fecha: Date
}

enum EstadoFinanciero {
    case controlado, cuidado, peligro
}

extension EstadoFinanciero {
    var titulo: String {
        switch self {
        case .controlado: "Vas controlado"
        case .cuidado: "Cuidado"
        case .peligro: "Peligro"
        }
    }

    var icono: String {
        switch self {
        case .controlado: "checkmark.circle.fill"
        case .cuidado: "exclamationmark.triangle.fill"
        case .peligro: "xmark.octagon.fill"
        }
    }
}

enum TipoAviso {
    case peligro, cuidado, info
}

struct Aviso: Identifiable {
    let id = UUID()
    let tipo: TipoAviso
    let titulo: String
    let detalle: String
    let destino: Pestana
}

struct Simulacion {
    let disponible: Decimal
    let disponiblePorDia: Decimal
    let estado: EstadoFinanciero
    let mensualidad: Decimal
}

struct ResumenFinanciero {
    let dineroActual: Decimal
    let cobrosPendientes: [CobroPendiente]
    let comprometido: Decimal
    let disponible: Decimal
    let fechaLimite: Date
    let diasRestantes: Int
    let disponiblePorDia: Decimal
    let estado: EstadoFinanciero
    let avisos: [Aviso]
    let mesesCubiertos: Decimal?

    init(cuentas: [Cuenta], suscripciones: [Suscripcion], movimientos: [Movimiento],
         metas: [Meta], perfil: Perfil?, hoy: Date = .now) {
        let calendario = Calendar.current
        let inicioDeHoy = calendario.startOfDay(for: hoy)
        let finDeCobros: Date
        if let siguienteIngreso = perfil?.siguienteIngreso(desde: inicioDeHoy) {
            fechaLimite = siguienteIngreso
            finDeCobros = siguienteIngreso
        } else if let mes = calendario.dateInterval(of: .month, for: inicioDeHoy),
                  let ultimoDia = calendario.date(byAdding: .day, value: -1, to: mes.end) {
            fechaLimite = calendario.startOfDay(for: ultimoDia)
            finDeCobros = mes.end
        } else {
            fechaLimite = inicioDeHoy
            finDeCobros = inicioDeHoy
        }

        dineroActual = cuentas.reduce(Decimal.zero) { total, cuenta in
            guard !cuenta.archivada, cuenta.tipo == .efectivo || cuenta.tipo == .debito else { return total }
            return total + cuenta.saldoActual
        }
        let activas = suscripciones.filter { $0.estado == .activa }
        var cobros: [CobroPendiente] = []
        var avisosDePrueba: [Aviso] = []
        var avisosDeCobro: [Aviso] = []

        for suscripcion in activas {
            var fecha = suscripcion.siguienteCobro(desde: inicioDeHoy)
            let diaHabitual = calendario.component(.day, from: suscripcion.proximoCobro)
            let diasParaCobro = calendario.dateComponents([.day], from: inicioDeHoy, to: fecha).day ?? 0
            if diasParaCobro >= 0, diasParaCobro <= suscripcion.diasDeAviso {
                avisosDeCobro.append(Aviso(
                    tipo: .info, titulo: "Próximo cobro de \(suscripcion.nombre)",
                    detalle: "\(suscripcion.monto.enMoneda()) \(Self.cuando(faltan: diasParaCobro)).",
                    destino: .suscripciones
                ))
            }
            if let finPrueba = suscripcion.finPruebaGratis,
               let diasParaFin = calendario.dateComponents(
                   [.day], from: inicioDeHoy, to: calendario.startOfDay(for: finPrueba)
               ).day, (0...3).contains(diasParaFin) {
                avisosDePrueba.append(Aviso(
                    tipo: .cuidado, titulo: "Termina la prueba de \(suscripcion.nombre)",
                    detalle: "Termina \(Self.cuando(faltan: diasParaFin)).", destino: .suscripciones
                ))
            }

            while fecha >= inicioDeHoy, fecha < finDeCobros {
                cobros.append(CobroPendiente(nombre: suscripcion.nombre, monto: suscripcion.monto, fecha: fecha))
                guard let siguiente = suscripcion.frecuencia.fechaSiguiente(
                    a: fecha, diaHabitual: diaHabitual, calendario: calendario
                ), siguiente > fecha else { break }
                fecha = calendario.startOfDay(for: siguiente)
            }
        }

        cobrosPendientes = cobros.sorted { $0.fecha < $1.fecha }
        comprometido = cobrosPendientes.reduce(.zero) { $0 + $1.monto }
        disponible = dineroActual - comprometido
        diasRestantes = max(1, calendario.dateComponents([.day], from: inicioDeHoy, to: finDeCobros).day ?? 1)
        disponiblePorDia = max(.zero, disponible) / Decimal(diasRestantes)
        estado = Self.calcularEstado(disponible: disponible, dineroActual: dineroActual)

        let inicioDeGastos = calendario.date(byAdding: .day, value: -29, to: inicioDeHoy) ?? inicioDeHoy
        let gastoReciente = movimientos.reduce(Decimal.zero) { total, movimiento in
            let fecha = calendario.startOfDay(for: movimiento.fecha)
            guard movimiento.tipo == .gasto, fecha >= inicioDeGastos, fecha <= inicioDeHoy else { return total }
            return total + movimiento.monto
        }
        let gastoMensual = gastoReciente > .zero
            ? gastoReciente
            : activas.reduce(Decimal.zero) { $0 + $1.costoAnual } / 12
        if let colchon = metas.first(where: { $0.esColchon }), gastoMensual > .zero {
            mesesCubiertos = colchon.aportado / gastoMensual
        } else {
            mesesCubiertos = nil
        }

        var listaDeAvisos: [Aviso] = []
        if estado == .peligro {
            listaDeAvisos.append(Aviso(
                tipo: .peligro, titulo: "No te alcanza para lo que viene",
                detalle: "Te faltan \((-disponible).enMoneda()).", destino: .futuro
            ))
        }
        listaDeAvisos += avisosDePrueba + avisosDeCobro
        if let mesesCubiertos, let perfil, mesesCubiertos < Decimal(perfil.metaColchonMeses) {
            let estilo = Decimal.FormatStyle(locale: Locale(identifier: "es_MX"))
                .precision(.fractionLength(0...2))
            listaDeAvisos.append(Aviso(
                tipo: .info, titulo: "Tu colchón aún está por debajo de tu meta",
                detalle: "Cubres \(mesesCubiertos.formatted(estilo)) de \(perfil.metaColchonMeses) meses.", destino: .metas
            ))
        }
        avisos = listaDeAvisos
    }

    func simular(compra: Decimal, meses: Int) -> Simulacion {
        let mensualidad = compra / Decimal(max(1, meses))
        let disponible = self.disponible - mensualidad
        return Simulacion(
            disponible: disponible,
            disponiblePorDia: max(.zero, disponible) / Decimal(diasRestantes),
            estado: Self.calcularEstado(disponible: disponible, dineroActual: dineroActual),
            mensualidad: mensualidad
        )
    }

    private static func calcularEstado(disponible: Decimal, dineroActual: Decimal) -> EstadoFinanciero {
        if disponible < .zero { return .peligro }
        if disponible <= dineroActual / 5 { return .cuidado }
        return .controlado
    }

    private static func cuando(faltan dias: Int) -> String {
        switch dias {
        case 0: "hoy"
        case 1: "mañana"
        default: "en \(dias) días"
        }
    }
}
