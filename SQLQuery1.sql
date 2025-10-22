-- Tabla Productos
CREATE TABLE Productos (
    IdProducto INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(100) NOT NULL,
    Precio DECIMAL(10,2) NOT NULL,
    Stock INT NOT NULL
);

-- Tabla Clientes
CREATE TABLE Clientes (
    IdCliente INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(100) NOT NULL,
    Correo NVARCHAR(100)
);

-- Tabla Órdenes
CREATE TABLE Ordenes (
    IdOrden INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT NOT NULL,
    IdProducto INT NOT NULL,
    Cantidad INT NOT NULL,
    Fecha DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (IdCliente) REFERENCES Clientes(IdCliente),
    FOREIGN KEY (IdProducto) REFERENCES Productos(IdProducto)
);


-- 3. DATOS INICIALES


-- Productos
INSERT INTO Productos (Nombre, Precio, Stock)
VALUES 
('Mouse inalámbrico', 15000, 30),
('Teclado mecánico', 35000, 20),
('Monitor 24"', 90000, 10),
('Audífonos Bluetooth', 25000, 15);

-- Clientes
INSERT INTO Clientes (Nombre, Correo)
VALUES 
('Carlos López', 'carlos@example.com'),
('María Jiménez', 'maria@example.com'),
('José Rodríguez', 'jose@example.com');

-- Órdenes (simulación inicial)
INSERT INTO Ordenes (IdCliente, IdProducto, Cantidad)
VALUES
(1, 2, 1),
(2, 1, 2);
GO


-- 4. CONSULTAS SELECT


-- a) Productos con precio mayor a cierto valor (ejemplo: 20000)
SELECT * FROM Productos
WHERE Precio > 20000;

-- b) Clientes con órdenes registradas
SELECT DISTINCT C.IdCliente, C.Nombre, C.Correo
FROM Clientes C
INNER JOIN Ordenes O ON C.IdCliente = O.IdCliente;
GO


-- 5. JOIN entre clientes y sus órdenes


SELECT 
    C.Nombre AS Cliente,
    P.Nombre AS Producto,
    O.Cantidad,
    O.Fecha
FROM Ordenes O
INNER JOIN Clientes C ON O.IdCliente = C.IdCliente
INNER JOIN Productos P ON O.IdProducto = P.IdProducto;
GO


-- 6. TRANSACCIÓN: SIMULAR UNA VENTA


BEGIN TRANSACTION;

BEGIN TRY
    DECLARE @IdProducto INT = 3;   -- Monitor 24"
    DECLARE @Cantidad INT = 1;
    DECLARE @IdCliente INT = 3;    -- José Rodríguez

    -- Verificar stock disponible
    IF (SELECT Stock FROM Productos WHERE IdProducto = @IdProducto) >= @Cantidad
    BEGIN
        -- Disminuir stock
        UPDATE Productos
        SET Stock = Stock - @Cantidad
        WHERE IdProducto = @IdProducto;

        -- Registrar la orden
        INSERT INTO Ordenes (IdCliente, IdProducto, Cantidad)
        VALUES (@IdCliente, @IdProducto, @Cantidad);

        -- Confirmar cambios
        COMMIT TRANSACTION;
        PRINT 'Venta registrada exitosamente.';
    END
    ELSE
    BEGIN
        RAISERROR('Stock insuficiente para realizar la venta.', 16, 1);
    END
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT 'Error en la transacción: ' + ERROR_MESSAGE();
END CATCH;
GO


-- 7. COMMIT FINAL Y REVISIÓN


-- Verificar que la venta se registró correctamente
SELECT * FROM Productos;
SELECT * FROM Ordenes;
