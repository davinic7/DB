-- =============================================================================
-- Script de Inicialización - Sistema de Gestión Parque Industrial de Catamarca
-- =============================================================================

-- 1. Extensiones
CREATE EXTENSION IF NOT EXISTS postgis;

-- 2. Tipos ENUM
DO $$ BEGIN
    CREATE TYPE rol_usuario AS ENUM ('admin', 'empresa', 'visitante');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE estado_noticia AS ENUM ('publicado', 'pendiente', 'archivado');
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 3. Tablas

-- Tabla: ParqueIndustrial
CREATE TABLE IF NOT EXISTS ParqueIndustrial (
    id_parque SERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    ubicacion TEXT,
    superficie NUMERIC(10, 2), -- en hectáreas o metros cuadrados
    infraestructura_disponible JSONB, -- JSON para flexibilidad
    coordenadas geometry(Point, 4326)
);

-- Tabla: Empresa
CREATE TABLE IF NOT EXISTS Empresa (
    id_empresa SERIAL PRIMARY KEY,
    razon_social VARCHAR(255) NOT NULL,
    rubro VARCHAR(100),
    contacto VARCHAR(255),
    telefono VARCHAR(50),
    cuit VARCHAR(20) UNIQUE NOT NULL,
    direccion TEXT,
    fecha_instalacion DATE,
    dotacion_total INTEGER,
    masculino INTEGER,
    femenino INTEGER,
    capacidad_instalada TEXT,
    consumo_energia NUMERIC(10, 2), -- kWh
    consumo_agua NUMERIC(10, 2), -- m3
    conexion_red_agua BOOLEAN DEFAULT FALSE,
    pozo_agua BOOLEAN DEFAULT FALSE,
    exporta BOOLEAN DEFAULT FALSE,
    productos_exporta TEXT,
    importa BOOLEAN DEFAULT FALSE,
    productos_importa TEXT,
    id_parque INTEGER REFERENCES ParqueIndustrial(id_parque),
    coordenadas geometry(Point, 4326)
);

-- Índices para búsqueda frecuente
CREATE INDEX IF NOT EXISTS idx_empresa_razon_social ON Empresa(razon_social);
CREATE INDEX IF NOT EXISTS idx_empresa_rubro ON Empresa(rubro);
CREATE INDEX IF NOT EXISTS idx_empresa_cuit ON Empresa(cuit);

-- Tabla: Usuario
CREATE TABLE IF NOT EXISTS Usuario (
    id_usuario SERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    contrasena VARCHAR(255) NOT NULL, -- Almacenar hash
    rol rol_usuario NOT NULL,
    id_empresa INTEGER REFERENCES Empresa(id_empresa) -- Nullable para admin/visitante
);

-- Tabla: ServicioIncentivo
CREATE TABLE IF NOT EXISTS ServicioIncentivo (
    id_servicio SERIAL PRIMARY KEY,
    tipo VARCHAR(100) NOT NULL,
    descripcion TEXT,
    disponibilidad VARCHAR(100),
    id_empresa INTEGER REFERENCES Empresa(id_empresa)
);

-- Tabla: NoticiaProyecto
CREATE TABLE IF NOT EXISTS NoticiaProyecto (
    id_noticia SERIAL PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    fecha DATE DEFAULT CURRENT_DATE,
    descripcion TEXT,
    estado estado_noticia DEFAULT 'pendiente',
    id_empresa INTEGER REFERENCES Empresa(id_empresa)
);

-- =============================================================================
-- Datos de Prueba
-- =============================================================================

-- Parque Industrial
INSERT INTO ParqueIndustrial (nombre, ubicacion, superficie, infraestructura_disponible, coordenadas)
VALUES (
    'Parque Industrial El Pantanillo',
    'Ruta Nacional 38, Catamarca',
    1500.00,
    '{"agua": true, "gas": true, "electricidad": "Media Tensión", "internet": "Fibra Óptica"}',
    ST_SetSRID(ST_MakePoint(-65.8050, -28.4950), 4326)
);

-- Empresas
INSERT INTO Empresa (
    razon_social, rubro, contacto, telefono, cuit, direccion, fecha_instalacion,
    dotacion_total, masculino, femenino, capacidad_instalada, consumo_energia, consumo_agua,
    conexion_red_agua, pozo_agua, exporta, productos_exporta, importa, productos_importa,
    id_parque, coordenadas
) VALUES
(
    'Textil Catamarca S.A.', 'Textil', 'Juan Pérez', '3834-123456', '30-11111111-1',
    'Calle 1, Lote 5', '2010-03-15', 150, 80, 70, '80% - 5000 prendas/mes', 12000.50, 500.00,
    true, false, true, 'Ropa de trabajo', true, 'Telas especiales',
    1, ST_SetSRID(ST_MakePoint(-65.8060, -28.4960), 4326)
),
(
    'AgroIndustrias del Valle', 'Alimenticio', 'Maria Gomez', '3834-654321', '30-22222222-2',
    'Calle 2, Lote 10', '2015-06-20', 45, 25, 20, '100% - 20 ton/mes', 8000.00, 1200.00,
    true, true, true, 'Aceitunas, Aceite', false, NULL,
    1, ST_SetSRID(ST_MakePoint(-65.8070, -28.4970), 4326)
),
(
    'Metalúrgica Andina', 'Metalúrgico', 'Carlos Ruiz', '3834-987654', '30-33333333-3',
    'Calle 3, Lote 2', '2005-01-10', 30, 28, 2, '60% - Estructuras', 15000.00, 100.00,
    true, false, false, NULL, true, 'Acero',
    1, ST_SetSRID(ST_MakePoint(-65.8080, -28.4980), 4326)
),
(
    'TecnoCat', 'Tecnología', 'Ana Lopez', '3834-112233', '30-44444444-4',
    'Calle 1, Lote 8', '2020-11-05', 15, 10, 5, 'N/A', 2000.00, 50.00,
    true, false, true, 'Software', false, NULL,
    1, ST_SetSRID(ST_MakePoint(-65.8055, -28.4955), 4326)
),
(
    'Plásticos del Norte', 'Plástico', 'Pedro Diaz', '3834-445566', '30-55555555-5',
    'Calle 4, Lote 12', '2012-08-30', 60, 40, 20, '90% - Envases', 10000.00, 300.00,
    true, false, false, NULL, true, 'Polímeros',
    1, ST_SetSRID(ST_MakePoint(-65.8090, -28.4990), 4326)
),
(
    'Logística Express', 'Logística', 'Sofia Martinez', '3834-778899', '30-66666666-6',
    'Calle 5, Lote 1', '2018-02-14', 25, 20, 5, 'N/A', 3000.00, 80.00,
    true, false, false, NULL, false, NULL,
    1, ST_SetSRID(ST_MakePoint(-65.8040, -28.4940), 4326)
),
(
    'Cerámica del Sol', 'Construcción', 'Luis Torres', '3834-223344', '30-77777777-7',
    'Calle 2, Lote 15', '2008-05-22', 80, 75, 5, '70% - Ladrillos', 25000.00, 2000.00,
    false, true, false, NULL, false, NULL,
    1, ST_SetSRID(ST_MakePoint(-65.8030, -28.4930), 4326)
),
(
    'Química Catamarca', 'Químico', 'Elena White', '3834-556677', '30-88888888-8',
    'Calle 3, Lote 20', '2016-09-10', 40, 20, 20, '50% - Detergentes', 6000.00, 800.00,
    true, true, true, 'Limpieza industrial', true, 'Reactivos',
    1, ST_SetSRID(ST_MakePoint(-65.8020, -28.4920), 4326)
),
(
    'Muebles del Oeste', 'Madera', 'Roberto Black', '3834-889900', '30-99999999-9',
    'Calle 4, Lote 7', '2014-04-01', 20, 18, 2, '85% - Mobiliario', 4000.00, 100.00,
    true, false, false, NULL, false, NULL,
    1, ST_SetSRID(ST_MakePoint(-65.8010, -28.4910), 4326)
),
(
    'Energía Solar NOA', 'Energía', 'Laura Green', '3834-001122', '30-00000000-0',
    'Calle 5, Lote 3', '2021-12-01', 10, 6, 4, 'N/A', 1000.00, 20.00,
    true, false, false, NULL, true, 'Paneles Solares',
    1, ST_SetSRID(ST_MakePoint(-65.8000, -28.4900), 4326)
);

-- Usuarios
-- Admins (Ministerio)
INSERT INTO Usuario (nombre, email, contrasena, rol, id_empresa) VALUES
('Admin Ministerio 1', 'admin1@catamarca.gov.ar', 'hash_secreto_1', 'admin', NULL),
('Admin Ministerio 2', 'admin2@catamarca.gov.ar', 'hash_secreto_2', 'admin', NULL),
('Admin Ministerio 3', 'admin3@catamarca.gov.ar', 'hash_secreto_3', 'admin', NULL);

-- Usuarios Empresa (1 por empresa)
INSERT INTO Usuario (nombre, email, contrasena, rol, id_empresa)
SELECT 
    'Usuario ' || razon_social, 
    'contacto@' || lower(replace(split_part(razon_social, ' ', 1), '.', '')) || '.com',
    'hash_empresa_' || id_empresa,
    'empresa',
    id_empresa
FROM Empresa;

-- Servicios / Incentivos
INSERT INTO ServicioIncentivo (tipo, descripcion, disponibilidad, id_empresa) VALUES
('Subsidio Energía', 'Descuento del 20% en tarifa eléctrica', 'Activo', 1),
('Capacitación', 'Programa de formación en seguridad industrial', 'Programado', 2),
('Crédito Fiscal', 'Bono fiscal por inversión en maquinaria', 'Otorgado', 3),
('Asesoría Exportación', 'Consultoría para ingreso a mercado chileno', 'En curso', 8),
('Gestión Ambiental', 'Certificación ISO 14001', 'Finalizado', 5);

-- Noticias / Proyectos
INSERT INTO NoticiaProyecto (titulo, descripcion, estado, id_empresa) VALUES
('Nueva línea de producción', 'Textil Catamarca inaugura línea de ropa ignífuga.', 'publicado', 1),
('Exportación récord', 'AgroIndustrias supera las 100 toneladas de aceitunas exportadas.', 'publicado', 2),
('Búsqueda de personal', 'TecnoCat busca desarrolladores Full Stack.', 'pendiente', 4),
('Ampliación de planta', 'Cerámica del Sol construirá nuevo galpón de almacenamiento.', 'pendiente', 7),
('Reporte de Sustentabilidad', 'Química Catamarca presenta su reporte anual 2024.', 'archivado', 8);

-- Fin del script
