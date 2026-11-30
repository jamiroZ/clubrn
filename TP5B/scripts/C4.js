db.Persona.updateOne(
 {
   _id: {
     tipoDni: "DNI",
     nroDni: "30000001"
   }
 },
 {
   $push: {
    "usuario.roles": {
      nombreRol: "Coordinador",
      fechaInicioRol: new Date(),
      fechaFinRol: null
     }
   }
 }
)


//para ver el rol se ejecuta la siguiente consulta
db.Persona.findOne(
    {
        _id: {
            tipoDni: "DNI",
            nroDni: "30000001"
        }
    },
    {
        nombre: 1,
        apellido: 1,
        "usuario.roles": 1
    }
)
