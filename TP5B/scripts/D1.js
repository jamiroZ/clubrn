//desde mongo3 (primario) insertamos la notificación con w: “majority”
db.Notificacion.insertOne(
    {
        fecha: new Date(),
        tipo: "Aviso",
        mensaje: "Prueba D1 escritura replicada",
        nombreUsuario: "DNI30000001"
    },
    {
        writeConcern: {
            w: "majority"
        }
    }
)

//Desde mongo2 (secundario) hacemos la lectura con readPreference: secondaryPreferred 
db.getMongo().setReadPref("secondaryPreferred")
db.Notificacion.find({ mensaje: "Prueba D1 escritura replicada" })



