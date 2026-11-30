// insercion sin mayoria, da error porque no hay primario
db.Notificacion.insertOne({ fecha: new Date(), tipo: "Aviso", mensaje: "Prueba D3 sin mayoria", nombreUsuario: "DNI30000001" })

// lectura sin mayoria
db.getMongo().setReadPref("secondaryPreferred")
db.Notificacion.find({ mensaje: "Prueba D1 escritura replicada" })