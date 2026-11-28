# Para empezar de cero:  docker rm -f mongo1 mongo2 mongo3 && docker network rm lbd-mongo


# 1) Red propia y tres nodos (solo mongo1 publica el puerto hacia el servidor)
docker network create lbd-mongo

docker run -d --name mongo1 --network lbd-mongo -p 27017:27017 mongo:7 \
  --replSet rsClubRN --bind_ip_all
docker run -d --name mongo2 --network lbd-mongo mongo:7 \
  --replSet rsClubRN --bind_ip_all
docker run -d --name mongo3 --network lbd-mongo mongo:7 \
  --replSet rsClubRN --bind_ip_all

# Evidencia: los tres contenedores en ejecucion
docker ps --filter name=mongo

# Esperar a que mongod este listo para aceptar conexiones
echo "Esperando a que mongo1 arranque..."
until docker exec mongo1 mongosh --quiet --eval 'db.adminCommand({ ping: 1 })' >/dev/null 2>&1; do
  sleep 2
done

# 2) Inicializar el conjunto de replicas desde mongo1
docker exec mongo1 mongosh --quiet --eval '
rs.initiate({
  _id: "rsClubRN",
  members: [
    { _id: 0, host: "mongo1:27017" },
    { _id: 1, host: "mongo2:27017" },
    { _id: 2, host: "mongo3:27017" }
  ]
})'

# Esperar la eleccion del primario (unos segundos)
echo "Esperando la eleccion del primario..."
sleep 15

# 3)  rol de cada nodo segun rs.status()
docker exec mongo1 mongosh --quiet --eval '
rs.status().members.map(m => ({ nodo: m.name, rol: m.stateStr }))'