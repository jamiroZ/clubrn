import java.io.*;
import java.text.*;
import java.util.*;
import com.toshiba.mwcloud.gs.*;

public class CargarGridDBMultiPut {
    public static void main(String[] args) throws Exception {
        Properties props = new Properties();
        props.setProperty("notificationMember", "172.28.0.10:10001");
        props.setProperty("clusterName", "dockerGridDB");
        props.setProperty("user", "admin");
        props.setProperty("password", "admin");

        // 1. Conexion (handshake + discovery de particiones)
        long c0 = System.nanoTime();
        GridStore store = GridStoreFactory.getInstance().getGridStore(props);
        store.getPartitionController().getPartitionCount();
        long c1 = System.nanoTime();

        // 2. Inicializacion (DROP + CREATE contenedor TimeSeries)
        List<ColumnInfo> cols = Arrays.asList(
            new ColumnInfo("fecha_hora", GSType.TIMESTAMP),
            new ColumnInfo("disciplina", GSType.STRING),
            new ColumnInfo("categoria", GSType.STRING),
            new ColumnInfo("presentes", GSType.INTEGER),
            new ColumnInfo("ausentes", GSType.INTEGER)
        );
        ContainerInfo info = new ContainerInfo("bench_sesion_ts", ContainerType.TIME_SERIES, cols, true);

        long i0 = System.nanoTime();
        store.dropContainer("bench_sesion_ts");
        TimeSeries<Row> ts = store.putTimeSeries("bench_sesion_ts", info, false);
        long i1 = System.nanoTime();

        // Lectura y parseo del CSV en memoria (fuera del cronometro)
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
        sdf.setTimeZone(TimeZone.getTimeZone("UTC"));

        List<Row> rows = new ArrayList<>();
        try (BufferedReader br = new BufferedReader(new FileReader(args[0]))) {
            String line;
            boolean first = true;
            while ((line = br.readLine()) != null) {
                if (line.trim().isEmpty() || line.startsWith("\"") || line.startsWith("$") || line.startsWith("#")) continue;
                String[] p = line.split(",");
                if (first && p[0].equalsIgnoreCase("fecha_hora")) { first = false; continue; }
                first = false;
                Row row = ts.createRow();
                row.setTimestamp(0, sdf.parse(p[0].trim()));
                row.setString(1, p[1].trim());
                row.setString(2, p[2].trim());
                row.setInteger(3, Integer.parseInt(p[3].trim()));
                row.setInteger(4, Integer.parseInt(p[4].trim()));
                rows.add(row);
            }
        }

        // 3. Carga masiva nativa (multiPut)
        long t0 = System.nanoTime();
        Map<String, List<Row>> map = new HashMap<>();
        map.put("bench_sesion_ts", rows);
        store.multiPut(map);
        long t1 = System.nanoTime();

        System.out.printf("Conexion: %.2f ms | Init: %.2f ms | multiPut (%d filas): %.2f ms%n",
            (c1 - c0) / 1_000_000.0,
            (i1 - i0) / 1_000_000.0,
            rows.size(),
            (t1 - t0) / 1_000_000.0);

        ts.close();
        store.close();
    }
}
