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