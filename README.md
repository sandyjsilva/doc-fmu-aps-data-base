# doc-fmu-aps-data-base
Este repositório documenta a evolução de um projeto prático em SQL Server, abrangendo desde a criação fundamental de um banco de dados até técnicas avançadas de otimização. O relatório a seguir detalha os conceitos aprendidos, os problemas (troubleshooting) simulados e as resoluções aplicadas em cada etapa.

O objetivo deste conjunto de scripts é demonstrar uma jornada de aprendizado em SQL Server, começando com um banco de dados simples (AULA) para gerenciar Amigos e Funcionarios, e evoluindo para um banco de dados de maior volume (BD_AULA_OTIMIZACAO) projetado para identificar e resolver gargalos de performance.

## Fundamentos e Criação (Aulas 3 e 4)
Nesta fase, o foco foi estabelecer a estrutura básica do banco de dados e garantir que as operações iniciais fossem executadas de forma segura e correta.
- Conceitos Principais
DDL (Data Definition Language): Comandos usados para definir a estrutura do banco.

CREATE DATABASE: Cria um novo banco de dados (contêiner para os dados).

CREATE TABLE: Define as colunas, tipos de dados (ex: INT, VARCHAR, DATE) e restrições (ex: PRIMARY KEY, NOT NULL) de uma tabela .

DML (Data Manipulation Language): Comandos usados para manipular os dados.

INSERT INTO: Adiciona novas linhas (registros) a uma tabela.

SELECT: Consulta e recupera dados de uma tabela.


**Troubleshooting e Resoluções**
Problema: Executar scripts repetidamente pode causar erros (ex: "Database 'AULA' já existe").

Resolução: Implementação de um "script de limpeza" no início. O código verifica se o banco de dados já existe e, em caso afirmativo, o derruba para garantir um ambiente limpo para cada execução

`````
IF DB_ID('AULA') IS NOT NULL
BEGIN
    -- ...
    DROP DATABASE AULA;
END
GO
CREATE DATABASE AULA;

`````

- Problema: Executar comandos de criação de tabela (como CREATE TABLE Amigos) no banco de dados errado (ex: no banco master, que é o padrão do SSMS) .

- Resolução: Uso explícito do comando USE AULA; para garantir que todos os comandos subsequentes sejam executados no contexto correto do banco de dados AULA.

## Transações e Concorrência (Aula 4)
Aqui, o foco foi garantir a integridade dos dados quando múltiplas operações ocorrem simultaneamente (concorrência).

#### Conceitos Principais

**ACID: Propriedades fundamentais que garantem a confiabilidade das transações.**

- Atomicidade (A): "Tudo ou nada". A transação é uma unidade indivisível; ou ela é executada por completo (COMMIT) ou é totalmente desfeita (ROLLBACK).
- Consistência (C): A transação leva o banco de um estado válido para outro.
- Isolamento (I): Transações concorrentes não interferem umas nas outras.
- Durabilidade (D): Uma vez que a transação é confirmada (COMMIT), as alterações são permanentes.

#### Níveis de Isolamento: Controlam como as transações "enxergam" as alterações feitas por outras.

**Troubleshooting e Resoluções**
- Problema: Uma operação falha no meio do caminho (ex: UPDATE em Produtos falha após um UPDATE anterior).
- Resolução: A Atomicidade é garantida pelo uso de BEGIN TRAN no início e ROLLBACK no final (em caso de erro) ou COMMIT (em caso de sucesso). A Aula 4 demonstra um ROLLBACK manual para reverter uma atualização de estoque não confirmada .


- Problema: Leitura Suja (Dirty Read). Uma transação (Janel-a 2) lê dados que outra transação (Janela 1) alterou, mas ainda não confirmou. Se a Janela 1 fizer ROLLBACK, a Janela 2 terá lido "lixo" (dados que nunca existiram).
- Resolução: O nível de isolamento padrão do SQL Server, READ COMMITTED, previne isso. A demonstração da Aula 4 mostra que, ao tentar ler o dado alterado (Janela 2), a consulta fica bloqueada, esperando a Janela 1 decidir entre COMMIT ou ROLLBACK . Isso garante que a Janela 2 leia apenas dados confirmados.


- Problema: Uma transação fica "presa" ou aberta por muito tempo, causando bloqueios (locks) em outras sessões.
- Resolução: A aula introduz ferramentas de diagnóstico, como DBCC OPENTRAN e a consulta a sys.dm_tran_session_transactions , para identificar quais sessões (session_id) estão mantendo transações abertas.

## Consultas Avançadas e Procedimentos (Aula 6)
Esta etapa foca em como escrever consultas complexas de forma eficiente e como encapsular essa lógica para reuso.

**Conceitos Principais**
- Ordem de Processamento Lógico do SELECT: O SQL não executa os comandos na ordem em que os escrevemos. A ordem lógica é (simplificadamente): FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY .

- Stored Procedures (SPs): Blocos de código SQL pré-compilados e armazenados no banco de dados. Elas melhoram a Performance (plano de execução em cache), Segurança (conceder permissão à SP, não às tabelas) e Reusabilidade .


**Troubleshooting e Resoluções**
- Problema: Tentar filtrar dados agregados (ex: AVG(Salario)) usando WHERE.
- Resolução: Entender a ordem de processamento. WHERE filtra linhas (antes da agregação); HAVING filtra grupos (depois da agregação). A consulta correta para "quais sexos têm média salarial acima de 6000" é:

`````
SELECT Sexo, AVG(Salario) AS MediaSalarial
FROM Funcionarios
GROUP BY Sexo
HAVING AVG(Salario) > 6000; [cite: 1524-1529]
`````

- Problema: Código SQL complexo (consultas, INSERTs) precisa ser executado repetidamente pela aplicação, aumentando o tráfego de rede e o risco de erros.
- Resolução: Encapsular a lógica em Stored Procedures. A Aula 6 demonstra:

1- sp_ListarTodosFuncionarios: Uma SP simples para SELECT .   
2- sp_ListarFuncionariosPorSexo: Uma SP com parâmetros de entrada (@Sexo CHAR(1)) para filtragem dinâmica .   
3- sp_InserirNovoFuncionario: Uma SP que executa DML (INSERT) e inclui tratamento de erros .    

- Problema: Uma falha de INSERT dentro de uma Stored Procedure pode parar a execução abruptamente.
- Resolução: Implementação de tratamento de erros estruturado usando BEGIN TRY ... END TRY e BEGIN CATCH ... END CATCH dentro da procedure .

## Otimização de Performance (Aulas 7 e 8)
A fase final foca em diagnosticar e resolver gargalos de performance em um banco de dados de grande volume (BD_AULA_OTIMIZACAO com 100.000+ registros).

**Conceitos Principais**
- Plano de Execução: O "mapa" visual que o SQL Server cria para executar uma consulta. Fundamental para diagnóstico.
- Índices (Index): Estruturas de dados que aceleram a busca de dados, evitando que o banco tenha que ler a tabela inteira.
- SARGability (Searchable Argument): A capacidade de uma consulta (um argumento na cláusula WHERE) de usar um índice. Consultas "Não SARGable" forçam o banco a ignorar índices.

 **Troubleshooting e Resoluções**
- Problema: Como saber por que uma consulta está lenta?
- Resolução: Usar as ferramentas de diagnóstico antes de executar a query:


1- SET STATISTICS IO ON;: Mostra o número de "Leituras Lógicas" (custo de I/O).   
2- SET STATISTICS TIME ON;: Mostra o tempo de CPU e o tempo decorrido.   
3- Analisar o Plano de Execução Real (Ctrl+M no SSMS).  

- Problema: Uma consulta em uma tabela de 100.000 linhas está muito lenta. O Plano de Execução mostra um Table Scan (ou Clustered Index Scan).
- Resolução: Um Table Scan significa que o SQL Server está lendo a tabela inteira. A solução é criar um Índice Non-Clustered (CREATE INDEX) nas colunas usadas no filtro WHERE (ex: Cidade e RendaMensal) . Isso transforma a operação em um Index Seek (uma busca direta, muito mais rápida).
- Problema: Uma consulta usando uma Função Escalar (SVF) (criada na Aula 7, como dbo.CalcularIdade) no WHERE é lenta, mesmo com um índice na coluna.

`````
-- LENTO! (Não SARGable)
WHERE dbo.CalcularIdade(DataNascimento) > 40; [cite: 1200]
`````

- Resolução: Funções escalares no WHERE são "caixas-pretas" para o otimizador e forçam uma execução "linha a linha" (RBAR - Row By Agonizing Row), impedindo o uso de índice. A solução é reescrever a consulta (Inlining) para que a lógica da função esteja diretamente no WHERE, tornando-a SARGable .

- Problema: A consulta foi escrita de forma Não SARGable, impedindo o uso de índices.

`````
-- LENTO! (Não SARGable)
WHERE YEAR(DataCadastro) = 2023; [cite: 1065]

-- LENTO! (Não SARGable)
WHERE Nome LIKE '%Maria%'; [cite: 1094]
`````

- Resolução: Reescrever as consultas para que o otimizador possa usar o índice.

`````
  -- RÁPIDO! (SARGable)
WHERE DataCadastro >= '2023-01-01' AND DataCadastro < '2024-01-01'; [cite: 1079]

-- RÁPIDO! (SARGable, se o índice for em 'Nome')
WHERE Nome LIKE 'Cliente_1%'; [cite: 1108]
`````

- Problema: A consulta usa SELECT *. O Plano de Execução mostra um Index Seek (bom) seguido de um Key Lookup (ruim), pois o índice não tinha todas as colunas do SELECT *.
- Resolução: Evitar SELECT * e especificar as colunas. Se todas as colunas forem necessárias, criar um Índice de Cobertura (Covering Index) usando a cláusula INCLUDE para adicionar as colunas ausentes ao índice. Isso elimina o Key Lookup e melhora drasticamente a performance .



## Como Usar este Repositório
Execute os scripts na ordem numérica das aulas (Aula 3, 4, 6, 7).

O script da Aula 8 é o mais completo para testes de performance. Ele cria seu próprio banco (BD_AULA_OTIMIZACAO) e o popula com 100.000+ registros.

Ao executar os scripts da Aula 8, ative o "Plano de Execução Real" (Ctrl+M) e a aba "Mensagens" no SSMS para comparar os custos de I/O e tempo das consultas "Problema" vs. "Otimizada".

<img src="blob:https://web.whatsapp.com/9c330b7f-04f4-43d4-80c2-7ff7d54b1b6d"/><img width="616" height="693" alt="image" src="https://github.com/user-attachments/assets/20d0881b-d563-441e-ab73-6ab973585681" />
