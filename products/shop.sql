-- 1. Seleziona il database (per sicurezza)
USE `shop_db`;

-- 2. Creazione della tabella dei prodotti
CREATE TABLE IF NOT EXISTS `products` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `price` DECIMAL(10, 2) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Inserimento di alcuni prodotti di test
INSERT INTO `products` (`name`, `price`) VALUES
('Arancia Tarocco', 2.20),
('Mela Morgana', 1.80),
('Banana Chiquita', 1.50),
('Kiwi Gold', 3.40);

-- 4. Creazione di una tabella utenti (opzionale, utile per sviluppi futuri/autenticazione)
CREATE TABLE IF NOT EXISTS `users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `username` VARCHAR(50) NOT NULL UNIQUE,
  `email` VARCHAR(100) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Inserimento di un utente di test
INSERT INTO `users` (`username`, `email`, `password`) VALUES
('admin', 'admin@shop.it', 'password123');