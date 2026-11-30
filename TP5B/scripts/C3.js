// 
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
