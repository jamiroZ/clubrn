//para consultar los cargos sin lookup se usa 
db.Persona.find(
    {
        cargos: {
            $exists: true
        }
    },
    {
        _id: 0,
        nombre: 1,
        apellido: 1,
        cargos: 1
    }
)



//consulta con agregacion y lookup para ver los cargos administrativos de las personas
db.Persona.aggregate([
  { unwind:"cargos" },
  { $lookup: { from: "CargoAdministrativo", localField: "cargos.idCargo", foreignField: "_id", as: "cargo" } },
  { unwind:"cargo" },
  { $project: { _id: 0, nombre: 1, apellido: 1, "cargos.fechaInicioCargo": 1, "cargos.fechaFinCargo": 1, "cargo.descripcion": 1 } }
])
