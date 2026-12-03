-- створення нової таблиці winner
CREATE TABLE names (
    id SERIAL PRIMARY KEY,
    name TEXT UNIQUE
);
-- всавлення в таблицю унікальних значень winner з генерального dataset
INSERT INTO names (name)
SELECT DISTINCT name
FROM customers
WHERE name IS NOT NULL;
-- вивести на екран новоутворену таблицю
SELECT * 
FROM customers;
-- додати в генеральний dataset колонку з id та створити foreign key
ALTER TABLE customers
ADD COLUMN name_id INTEGER REFERENCES names(id);
-- внести в колонку з id значення id з залежної таблиці 
UPDATE customers as cu
SET name_id = (
    SELECT n.id 
    FROM  names as n
    WHERE cu.name = n.name
);
-- видалення непотрібної колонки
ALTER TABLE customers
DROP COLUMN name;