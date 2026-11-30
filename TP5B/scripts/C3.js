//antes de la consulta se tiene que ejecutar el siguiente script si se quiere ver algun resultado
db.Cuota.insertOne({
    socio: { tipoDni: "DNI", nroDni: "30000002" },
    periodo: "2026-11",
    tipo: "federacion",
    fecha: new Date("2026-11-29T12:00:00Z"),
    monto: 30000,
    estadoDePago: "No saldada"
})

// consulta: Elimina un registro especial de esta semana, muestra el antes y el despues, y muestra un caso cuando no hay coincidencias 
(() => {
    const inicio = new Date();
    inicio.setDate(inicio.getDate() - inicio.getDay());
    inicio.setHours(0, 0, 0, 0);

    const fin = new Date(inicio);
    fin.setDate(fin.getDate() + 7);
    //se fija que la fecha este dentro de la ultima semana 
    const filtro = { tipo: "federacion", fecha: { $gte: inicio, $lt: fin } };

    const antes = db.Cuota.countDocuments({ tipo: "federacion" });
    const borrado = db.Cuota.deleteOne(filtro);
    const despues = db.Cuota.countDocuments({ tipo: "federacion" });
    const sinCoincidencias = db.Cuota.deleteOne(filtro);

    return { antes, borrado, despues, sinCoincidencias };
})()
