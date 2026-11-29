(() => {
  const limite = new Date();
  limite.setFullYear(limite.getFullYear() - 1);
  return db.Cuota.find({
    estadoDePago: "Anulada",
    fecha: { $lte: limite }
  }).toArray();
})()
