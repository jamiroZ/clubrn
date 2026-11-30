// a) compromiso exitoso
const sesion1 = db.getMongo().startSession()
const bd1 = sesion1.getDatabase("clubrn")
sesion1.startTransaction({ readConcern: { level: "snapshot" }, writeConcern: { w: "majority" } })
try {
  print(bd1.Persona.updateOne(
    { _id: { tipoDni: "DNI", nroDni: "30000002" } },
    { $set: { esFederado: true } }
  ))
  print(bd1.Cuota.insertOne({
    socio: { tipoDni: "DNI", nroDni: "30000002" },
    periodo: "2026-11",
    tipo: "federacion",
    fecha: new Date(),
    monto: 30000,
    estadoDePago: "Saldada",
    pago: { fecha: new Date(), monto: 30000 }
  }))
  sesion1.commitTransaction()
} catch (e) {
  sesion1.abortTransaction()
  throw e
} finally {
  sesion1.endSession()
}

// b) rollback provocado con un monto negativo
const sesion2 = db.getMongo().startSession()
const bd2 = sesion2.getDatabase("clubrn")
sesion2.startTransaction({ readConcern: { level: "snapshot" }, writeConcern: { w: "majority" } })
try {
  print(bd2.Persona.updateOne(
    { _id: { tipoDni: "DNI", nroDni: "30000004" } },
    { $set: { esFederado: true } }
  ))
  print(bd2.Cuota.insertOne({
    socio: { tipoDni: "DNI", nroDni: "30000004" },
    periodo: "2026-11",
    tipo: "federacion",
    fecha: new Date(),
    monto: -30000,
    estadoDePago: "Saldada",
    pago: { fecha: new Date(), monto: 30000 }
  }))
  sesion2.commitTransaction()
} catch (e) {
  sesion2.abortTransaction()
  throw e
} finally {
  sesion2.endSession()
}