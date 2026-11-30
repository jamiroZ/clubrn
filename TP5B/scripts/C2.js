// persona que pertenecen a la categoria socio, cuyo nombre empieza con M y su fecha de nacimiento es anterior al 01/01/2000
(() => {
    const limiteNacimiento = new Date('2000-01-01');
    return db.Persona.find({
        nombre: {$regex: "^M"},
        fechaNacimiento: {$lt: limiteNacimiento},
        tipos: "socio"
    }, { nombre: 1, apellido: 1, fechaNacimiento: 1, tipos: 1 
    }).toArray()
}
)()