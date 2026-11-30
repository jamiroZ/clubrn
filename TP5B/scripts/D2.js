//desde alguno de los nodos del replicaset (mongo1, mongo2 o mongo3) podemos ver el estado de los nodos
rs.status().members.map(m => ({ nodo: m.name, estado: m.stateStr }))


/*desde una terminal, detenemos el nodo y registramos la fecha con el siguiente script
 date -u; docker stop mongo3
*/

//esperamos unos segundos y luego desde algunos de los nodos que no fueron detenidos (mongo1 o mongo2) ejecutamos el siguiente script
rs.status().members.map(m => ({ nodo: m.name, estado: m.stateStr, eleccion: m.electionDate }))



//por ultimo, recuperamos el nodo y vemos como quedaron los estados de los nodos
//docker start mongo3 
rs.status().members.map(m => ({ nodo: m.name, estado: m.stateStr }))

