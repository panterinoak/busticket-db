INSERT dbo.Ruta(Origen,Destino) VALUES (N'Lima',N'Ica'),(N'Lima',N'Trujillo');
INSERT dbo.Bus(Placa) VALUES ('DEMO-01'),('DEMO-02');
INSERT dbo.Asiento(BusID,Numero)
SELECT b.BusID,n.Numero FROM dbo.Bus b CROSS JOIN (VALUES(1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12)) n(Numero);
DECLARE @dia datetime2(0)=CONVERT(date,DATEADD(day,7,SYSUTCDATETIME()));
INSERT dbo.Viaje(RutaID,BusID,SalidaUTC,Tarifa) VALUES
(1,1,DATEADD(hour,13,@dia),45.00),(1,1,DATEADD(hour,21,@dia),50.00),(2,2,DATEADD(hour,23,@dia),90.00);
