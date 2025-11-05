CREATE TABLE Produtos (
ID INT PRIMARY KEY,
Nome VARCHAR(100) NOT NULL,
Estoque INT NOT NULL
);
GO

INSERT INTO Produtos (ID, Nome, Estoque) VALUES
(1, 'Notebook', 50),
(2, 'Mouse', 200),
(3, 'Teclado', 150);
GO

SELECT * FROM Produtos;

SELECT Estoque FROM Produtos WHERE ID = 1;

BEGIN TRAN;

UPDATE Produtos
SET Estoque = 40
WHERE ID = 1;
-- Mostra o valor modificado (40), visível apenas para esta sessão [cite: 82]
SELECT Estoque FROM Produtos WHERE ID = 1;

ROLLBACK;


SELECT Estoque FROM Produtos WHERE ID = 1;

SELECT Estoque FROM Produtos WHERE ID = 2;

BEGIN TRAN;

UPDATE Produtos
SET Estoque = 190
WHERE ID = 2;

SELECT Estoque FROM Produtos WHERE ID = 2;

COMMIT;

SELECT Estoque FROM Produtos WHERE ID = 2;

SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
GO

SELECT @@SPID AS 'SPID Janela 1';
BEGIN TRAN;

UPDATE Produtos
SET Estoque = Estoque - 10
WHERE ID = 1;

ROLLBACK; 

ET TRANSACTION ISOLATION LEVEL READ COMMITTED; [cite: 121]

SELECT Estoque FROM Produtos WHERE ID = 1;
GO

SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED; [cite: 127]
SELECT Estoque FROM Produtos WHERE ID = 1;
SQL

SELECT
    st.session_id,
    es.login_name,
    DB_NAME(st.database_id) AS database_name,
    at.name AS transaction_name,
    at.transaction_begin_time,
    at.transaction_state
FROM sys.dm_tran_session_transactions st
JOIN sys.dm_tran_active_transactions at ON st.transaction_id = at.transaction_id
JOIN sys.dm_exec_sessions es ON st.session_id = es.session_id
WHERE st.is_user_transaction = 1;
GO

DBCC OPENTRAN;
GO

INSERT INTO Funcionarios (Nome, DataAdmissao, Sexo, Salario, VL_Desconto) VALUES
('Carlos Eduardo', '2020-01-15', 'M', 5500.00, 55.00),
('Diana Almeida', '2021-03-20', 'F', 6200.00, 62.00),
('Evandro Rocha', '2019-07-01', 'M', 4800.00, 0.00),
('Fabiola Gomes', '2022-11-10', 'F', 7500.00, 150.00),
('Gustavo Pires', '2023-02-28', 'M', 5800.00, NULL),
('Helena Dias', '2020-09-05', 'F', 6000.00, 60.00),
('Igor Castro', '2021-08-12', 'M', 5100.00, 51.00),
('Juliana Melo', '2018-05-25', 'F', 8000.00, 800.00);
GO

SELECT
    Nome,
    DataAdmissao,
    Sexo,
    Salario
FROM Funcionarios
WHERE Sexo = 'F' AND YEAR(DataAdmissao) > 2020;

SELECT
    Sexo,
    AVG(Salario) AS MediaSalarial
FROM Funcionarios
GROUP BY Sexo
HAVING AVG(Salario) > 6000;

(SELECT TOP 1 Nome, DataAdmissao FROM Funcionarios ORDER BY DataAdmissao ASC)
UNION ALL
(SELECT TOP 1 Nome, DataAdmissao FROM Funcionarios ORDER BY DataAdmissao DESC);
GO

SELECT TOP 3
    YEAR(DataAdmissao) AS AnoAdmissao,
    AVG(Salario) AS MediaSalarialAno
FROM Funcionarios
GROUP BY YEAR(DataAdmissao)
ORDER BY MediaSalarialAno DESC;
GO

SELECT
    Nome,
    Salario
FROM Funcionarios
ORDER BY Nome
OFFSET 5 ROWS
FETCH NEXT 5 ROWS ONLY; 
GO

SELECT DISTINCT YEAR(DataAdmissao) AS AnoAdmissaoUnico
FROM Funcionarios
ORDER BY AnoAdmissaoUnico;

SELECT
    Nome,
    Salario,
    CASE
        WHEN Salario < 5000 THEN 'Baixo'
        WHEN Salario >= 5000 AND Salario < 7000 THEN 'Médio'
        ELSE 'Alto'
    END AS FaixaSalarial
FROM Funcionarios
ORDER BY Salario DESC;

CREATE PROCEDURE sp_ListarTodosFuncionarios
AS
BEGIN
    SELECT
        FuncionarioID,
        Nome,
        DataAdmissao,
        Sexo,
        Salario,
        VL_Desconto
    FROM Funcionarios
    ORDER BY Nome;
END;
GO

EXEC sp_ListarTodosFuncionarios;

CREATE PROCEDURE sp_ListarFuncionariosPorSexo
    @Sexo CHAR(1) 
AS
BEGIN
    IF @Sexo NOT IN ('F', 'M')
    BEGIN
        PRINT 'Erro: O parâmetro @Sexo deve ser F ou M.';
        RETURN -1; 
    END
    SELECT
        FuncionarioID,
        Nome,
        DataAdmissao,
        Sexo,
        Salario,
        VL_Desconto
    FROM Funcionarios
    WHERE Sexo = @Sexo
    ORDER BY Nome;
END;
GO
EXEC sp_ListarFuncionariosPorSexo @Sexo = 'F';
EXEC sp_ListarFuncionariosPorSexo @Sexo = 'X';

CREATE PROCEDURE sp_InserirNovoFuncionario
    @Nome VARCHAR(100),
    @DataAdmissao DATE,
    @Sexo CHAR(1),
    @Salario NUMERIC(18,2),
    @VL_Desconto NUMERIC(18,2) = NULL 
AS
BEGIN

BEGIN TRY
        INSERT INTO Funcionarios (Nome, DataAdmissao, Sexo, Salario, VL_Desconto)
        VALUES (@Nome, @DataAdmissao, @Sexo, @Salario, @VL_Desconto);
        
        PRINT 'Novo funcionário inserido com sucesso!';
        SELECT SCOPE_IDENTITY() AS NovoFuncionarioID;
    END TRY

    BEGIN CATCH
        PRINT 'Erro ao inserir funcionário: ' + ERROR_MESSAGE(); [cite: 412]
    END CATCH
END;
GO

EXEC sp_InserirNovoFuncionario
    @Nome = 'Mariana Lima',
    @DataAdmissao = '2024-01-01',
    @Sexo = 'F',
    @Salario = 7000.00,
    @VL_Desconto = 70.00;
GO

EXEC sp_ListarTodosFuncionarios; 

ALTER PROCEDURE sp_ListarTodosFuncionarios
AS
BEGIN
    SELECT
        FuncionarioID, Nome, DataAdmissao, Sexo, Salario, VL_Desconto
    FROM Funcionarios
    WHERE Sexo = 'M' 
    ORDER BY Nome;
END;
GO
PRINT 'Stored Procedure sp_ListarTodosFuncionarios ALTERADA.'; [cite: 448]
EXEC sp_ListarTodosFuncionarios; [cite: 449]

ALTER PROCEDURE sp_ListarTodosFuncionarios
AS
BEGIN
    SELECT
        FuncionarioID, Nome, DataAdmissao, Sexo, Salario, VL_Desconto
    FROM Funcionarios
    ORDER BY Nome;
END;
GO
PRINT 'Stored Procedure sp_ListarTodosFuncionarios revertida.'; [cite: 465]
EXEC sp_ListarTodosFuncionarios; [cite: 466]

USE AULA;
GO
CREATE FUNCTION fn_CalcularIdade (@DataNascimento DATE)
RETURNS INT
AS
BEGIN
    DECLARE @Idade INT;

    SET @Idade = DATEDIFF(year, @DataNascimento, GETDATE());
    IF (MONTH(@DataNascimento) > MONTH(GETDATE())) OR
       (MONTH(@DataNascimento) = MONTH(GETDATE()) AND DAY(@DataNascimento) > DAY(GETDATE()))
    BEGIN
        SET @Idade = @Idade - 1; [cite: 1250]
    END;
    
    RETURN @Idade;
END;
GO


SELECT dbo.fn_CalcularIdade('1990-07-15') AS IdadeCalculada;

SELECT
    Nome,
    DataNascimento,
    dbo.fn_CalcularIdade(DataNascimento) AS IdadeAtual
FROM Alunos;
SQL

USE AULA;
GO
CREATE FUNCTION fn_DisciplinasPorCurso (@CursoID INT)
RETURNS TABLE
AS
RETURN
(
    SELECT
        ID,
        NomeDisciplina,
        CargaHoraria
    FROM Disciplinas
    WHERE CursoID = @CursoID 
);
GO


SELECT * FROM dbo.fn_DisciplinasPorCurso(1);


SELECT
    C.NomeCurso,
    D.NomeDisciplina,
    D.CargaHoraria
FROM Cursos C
CROSS APPLY dbo.fn_DisciplinasPorCurso(C.ID) AS D;


USE AULA;
GO
CREATE FUNCTION fn_AlunosComStatusNotas (
    @LimiteAprovacao DECIMAL(4,2),
    @LimiteRecuperacao DECIMAL(4,2)
)
RETURNS @TabelaResultados TABLE
(
    AlunoID INT,
    NomeAluno VARCHAR(100),
    MediaNotas DECIMAL(4,2),
    StatusNota VARCHAR(50)
)
AS
BEGIN 
    INSERT INTO @TabelaResultados (AlunoID, NomeAluno, MediaNotas, StatusNota)
    SELECT
        A.ID,
        A.Nome,
        AVG(N.Nota) AS MediaNotas,
        CASE
            WHEN AVG(N.Nota) >= @LimiteAprovacao THEN 'Aprovado'
            WHEN AVG(N.Nota) >= @LimiteRecuperacao THEN 'Recuperação'
            ELSE 'Reprovado'
        END AS StatusNota
    FROM Alunos A
    LEFT JOIN Notas N ON A.ID = N.AlunoID
    GROUP BY A.ID, A.Nome;
    
    RETURN; 
GO


SELECT * FROM dbo.fn_AlunosComStatusNotas(7.0, 5.0);


IF DB_ID('BD_AULA_OTIMIZACAO') IS NOT NULL
BEGIN
    ALTER DATABASE BD_AULA_OTIMIZACAO SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BD_AULA_OTIMIZACAO;
END
GO
CREATE DATABASE BD_AULA_OTIMIZACAO; [cite: 755]
GO
USE BD_AULA_OTIMIZACAO; [cite: 757]
GO
CREATE TABLE Clientes (
    ClienteID INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(255) NOT NULL,
    Sobrenome VARCHAR(255) NOT NULL,
    Email VARCHAR(255) UNIQUE NOT NULL,
    DataNascimento DATE,
    DataCadastro DATETIME DEFAULT GETDATE(),
    Cidade VARCHAR(100),
    Estado CHAR(2),
    Pais VARCHAR(50),
    RendaMensal DECIMAL(10, 2),
    Ativo BIT DEFAULT 1
);
GO

-- --- Passo 1: Configuração do Ambiente de Otimização ---

-- CUIDADO: Apaga o banco de dados se ele já existir [cite: 749-753]
IF DB_ID('BD_AULA_OTIMIZACAO') IS NOT NULL
BEGIN
    ALTER DATABASE BD_AULA_OTIMIZACAO SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE BD_AULA_OTIMIZACAO;
END
GO
CREATE DATABASE BD_AULA_OTIMIZACAO; [cite: 755]
GO
USE BD_AULA_OTIMIZACAO; [cite: 757]
GO

CREATE TABLE Clientes (
    ClienteID INT IDENTITY(1,1) PRIMARY KEY,
    Nome VARCHAR(255) NOT NULL,
    Sobrenome VARCHAR(255) NOT NULL,
    Email VARCHAR(255) UNIQUE NOT NULL,
    DataNascimento DATE,
    DataCadastro DATETIME DEFAULT GETDATE(),
    Cidade VARCHAR(100),
    Estado CHAR(2),
    Pais VARCHAR(50),
    RendaMensal DECIMAL(10, 2),
    Ativo BIT DEFAULT 1
);
GO


DECLARE @i INT = 1;
DECLARE @MaxRows INT = 100000; [cite: 779]
PRINT 'Iniciando inserção de dados...';
WHILE @i <= @MaxRows
BEGIN
    INSERT INTO Clientes (Nome, Sobrenome, Email, DataNascimento, Cidade, Estado, Pais, RendaMensal, Ativo)
    VALUES (
        'Cliente_' + CAST(@i AS VARCHAR(10)),
        'Sobrenome_' + CAST(@i AS VARCHAR(10)),
        'email' + CAST(@i AS VARCHAR(10)) + '@example.com',
        DATEADD(day, -CAST(RAND() * 365 * 50 AS INT), GETDATE()), -- Idade aleatória
        CASE CAST(RAND() * 5 AS INT)
            WHEN 0 THEN 'São Paulo' WHEN 1 THEN 'Rio de Janeiro' WHEN 2 THEN 'Belo Horizonte'
            WHEN 3 THEN 'Curitiba' ELSE 'Porto Alegre' END,
        CASE CAST(RAND() * 5 AS INT)
            WHEN 0 THEN 'SP' WHEN 1 THEN 'RJ' WHEN 2 THEN 'MG'
            WHEN 3 THEN 'PR' ELSE 'RS' END,
        'Brasil',
        CAST(RAND() * 10000 + 1500 AS DECIMAL(10, 2)), 
        CASE WHEN RAND() > 0.1 THEN 1 ELSE 0 END 
    );
    SET @i = @i + 1;
    IF @i % 10000 = 0 PRINT 'Inseridos ' + CAST(@i AS VARCHAR(10)) + ' registros.'; [cite: 808-810]
END;
PRINT 'Inserção de dados concluída.';
GO
SELECT COUNT(*) AS TotalClientes FROM Clientes;
GO

-- --- Passo 3: Ferramentas de Análise de Performance ---
USE BD_AULA_OTIMIZACAO;
GO
-- Habilita a coleta de estatísticas de I/O (Leituras) e Tempo (CPU) [cite: 827-828]
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT ClienteID, Nome, Email
FROM Clientes
WHERE Cidade = 'São Paulo'; [cite: 831-833]
GO
SET STATISTICS IO OFF; [cite: 836]
SET STATISTICS TIME OFF; [cite: 837]
GO


CREATE FUNCTION dbo.CalcularIdade (@DataNascimento DATE)
RETURNS INT
AS
BEGIN
    DECLARE @Idade INT;
    SET @Idade = DATEDIFF(year, @DataNascimento, GETDATE()) -
        CASE WHEN MONTH(@DataNascimento) > MONTH(GETDATE()) OR
            (MONTH(@DataNascimento) = MONTH(GETDATE()) AND DAY(@DataNascimento) > DAY(GETDATE()))
        THEN 1 ELSE 0 END;
    RETURN @Idade;
END;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO
SELECT
    ClienteID, Nome, DataNascimento,
   
    dbo.CalcularIdade(DataNascimento) AS Idade
FROM Clientes
WHERE Cidade = 'Curitiba' AND Ativo = 1; [cite: 877]
GO
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
GO

-- SOLUÇÃO: (Discutida no Exercício 3) Reescrever a lógica da função
-- diretamente na consulta (inline) para evitar a chamada por linha. [cite: 1128]


PRINT '--- Consulta SEM Índices (Table Scan) ---'; [cite: 893]
SET STATISTICS IO ON; SET STATISTICS TIME ON;
GO
SELECT ClienteID, Nome, Sobrenome, RendaMensal
FROM Clientes
WHERE RendaMensal > 5000 AND Cidade = 'Belo Horizonte';
GO


SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
GO


CREATE NONCLUSTERED INDEX IX_Clientes_Cidade_RendaMensal
ON Clientes (Cidade, RendaMensal);
GO

PRINT '--- Consulta COM Índices (Index Seek) ---'; [cite: 933]
SET STATISTICS IO ON; SET STATISTICS TIME ON;
GO
SELECT ClienteID, Nome, Sobrenome, RendaMensal
FROM Clientes
WHERE RendaMensal > 5000 AND Cidade = 'Belo Horizonte'; [cite: 937-939]
GO
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
GO

CREATE NONCLUSTERED INDEX IX_Clientes_Cidade_RendaMensal_CoveringNome
ON Clientes (Cidade, RendaMensal)
INCLUDE (Nome); 
GO

PRINT '--- Consulta COM Covering Index ---'; [cite: 964]
SET STATISTICS IO ON; SET STATISTICS TIME ON;
GO

SELECT Nome, Cidade, RendaMensal
FROM Clientes
WHERE Cidade = 'São Paulo' AND RendaMensal BETWEEN 3000 AND 7000; [cite: 968-970]
GO
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
GO


PRINT '--- Consulta NÃO SARGable (função na coluna indexada) ---'; [cite: 982]
SELECT ClienteID, Nome, DataCadastro
FROM Clientes
WHERE YEAR(DataCadastro) = 2023; 
GO

PRINT '--- Consulta SARGable (range de datas) ---'; [cite: 997]
SELECT ClienteID, Nome, DataCadastro
FROM Clientes
WHERE DataCadastro >= '2023-01-01' AND DataCadastro < '2024-01-01';
GO

PRINT '--- Consulta NÃO SARGable (LIKE %string) ---'; [cite: 1011]
SELECT ClienteID, Nome, Email
FROM Clientes
WHERE Nome LIKE '%Maria%'; [cite: 1019]
GO

PRINT '--- Consulta SARGable (LIKE string%) ---'; [cite: 1026]
SELECT ClienteID, Nome, Email
FROM Clientes
WHERE Nome LIKE 'Cliente_1%'; [cite: 1033]
GO


PRINT '--- Consulta com SELECT * ---'; [cite: 1044]
SET STATISTICS IO ON; SET STATISTICS TIME ON;
GO

SELECT *
FROM Clientes
WHERE Cidade = 'Curitiba' AND Ativo = 1;
GO

SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
GO

PRINT '--- Consulta com colunas específicas ---'; [cite: 1056]
SET STATISTICS IO ON; SET STATISTICS TIME ON;
GO

SELECT ClienteID, Nome, Email, Cidade
FROM Clientes
WHERE Cidade = 'Curitiba' AND Ativo = 1;
GO
SET STATISTICS IO OFF; SET STATISTICS TIME OFF;
GO

-- --- Configuração do Exercício 4 (Tabela de Pedidos) ---
-- Criação da tabela Pedidos para o exercício 4 [cite: 1134-1146]
IF OBJECT_ID('Pedidos', 'U') IS NOT NULL DROP TABLE Pedidos;
GO
CREATE TABLE Pedidos (
    PedidoID INT IDENTITY(1,1) PRIMARY KEY,
    ClienteID INT NOT NULL,
    DataPedido DATETIME DEFAULT GETDATE(),
    ValorTotal DECIMAL(10, 2),
    CONSTRAINT FK_Pedidos_Clientes FOREIGN KEY (ClienteID) REFERENCES Clientes(ClienteID)
);
GO
-- Popula Pedidos (alguns pedidos para clientes) [cite: 1148-1161]
DECLARE @j INT = 1;
DECLARE @TotalClientes INT = (SELECT COUNT(*) FROM Clientes);
WHILE @j <= @TotalClientes
BEGIN
    INSERT INTO Pedidos (ClienteID, DataPedido, ValorTotal)
    VALUES (@j, DATEADD(day, -CAST(RAND() * 365 * 3 AS INT), GETDATE()), CAST(RAND() * 1000 + 50 AS DECIMAL(10, 2)));
    IF RAND() > 0.5 -- Alguns clientes com mais de um pedido
    BEGIN
        INSERT INTO Pedidos (ClienteID, DataPedido, ValorTotal)
        VALUES (@j, DATEADD(day, -CAST(RAND() * 365 * 3 AS INT), GETDATE()), CAST(RAND() * 1000 + 50 AS DECIMAL(10, 2)));
    END
    SET @j = @j + 1;
END;
GO
-- Crie um índice na coluna ClienteID da tabela Pedidos para otimizar o JOIN [cite: 1163-1169]
IF EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_Pedidos_ClienteID' AND object_id = OBJECT_ID('Pedidos'))
    DROP INDEX IX_Pedidos_ClienteID ON Pedidos;
GO
CREATE NONCLUSTERED INDEX IX_Pedidos_ClienteID ON Pedidos (ClienteID);
GO

-- --- Consulta Problema Exercicio 4 (JOIN e SELECT *) --- [cite: 1171]
SELECT *
FROM Clientes c
INNER JOIN Pedidos p ON c.ClienteID = p.ClienteID
WHERE c.Cidade = 'São Paulo' AND p.ValorTotal > 500; [cite: 1172-1175]
GO