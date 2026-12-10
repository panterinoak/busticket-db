-- Ejecutar �nicamente en una base de demostraci�n nueva, despu�s de sql/01 a sql/04.
SET NOCOUNT ON;
DECLARE @pasajero int, @id int, @token uniqueidentifier=NEWID(), @otro uniqueidentifier=NEWID();
DECLARE @doc varchar(16)=LEFT(REPLACE(CONVERT(varchar(36),NEWID()),'-',''),16);
INSERT dbo.Pasajero(Operador,Documento,Nombre) VALUES ('pruebas',@doc,N'Pasajero ficticio');
SET @pasajero=CONVERT(int,SCOPE_IDENTITY());
EXEC dbo.sp_RegistrarReserva 'pruebas',@token,@pasajero,1,1;
EXEC dbo.sp_RegistrarReserva 'pruebas',@token,@pasajero,1,1;
IF (SELECT COUNT(*) FROM dbo.Reserva WHERE Solicitud=@token)<>1 THROW 52000,'Reserva duplicada al reintentar.',1;
BEGIN TRY
    EXEC dbo.sp_RegistrarReserva 'pruebas',@otro,@pasajero,1,1;
    THROW 52001,'Se acept� una segunda reserva.',1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER()<>51009 THROW;
END CATCH;
SET @id=(SELECT ReservaID FROM dbo.Reserva WHERE Solicitud=@token);
EXEC dbo.sp_RegistrarPago 'pruebas',@id,'EFECTIVO';
EXEC dbo.sp_RegistrarPago 'pruebas',@id,'EFECTIVO';
IF (SELECT COUNT(*) FROM dbo.Pago p JOIN dbo.Comprobante c ON c.PagoID=p.PagoID WHERE p.ReservaID=@id)<>1
    THROW 52002,'El pago no tiene un comprobante �nico.',1;
EXEC dbo.sp_RegistrarReserva 'pruebas',@otro,@pasajero,2,1;
PRINT 'OK: unicidad, reintento de reserva, pago y asiento en otra salida.';
