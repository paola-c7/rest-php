<?php
// --------------------------------------------------------------------------
// 1. CONFIGURAZIONE CORS (Sblocco per i browser degli studenti)
// --------------------------------------------------------------------------
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

// --------------------------------------------------------------------------
// 2. CONNESSIONE AL DATABASE E RECUPERO METODO HTTP
// --------------------------------------------------------------------------
require_once "db.php";
$method = $_SERVER['REQUEST_METHOD'];

// --------------------------------------------------------------------------
// 3. ROUTING CON QUERY PARAMETERS (?id=)
// --------------------------------------------------------------------------
// PHP legge automaticamente i parametri dopo il '?' nell'array superglobale $_GET.
// Es. se l'URL è api.php?id=4 -> $_GET['id'] conterrà "4"
$id = (isset($_GET['id']) && is_numeric($_GET['id'])) ? (int)$_GET['id'] : null;

// --------------------------------------------------------------------------
// 4. GESTIONE DELLE OPERAZIONI CRUD
// --------------------------------------------------------------------------
switch ($method) {
    
    // GET: Leggi tutti o un singolo prodotto
    case 'GET':
        if ($id) {
            // Caso singolo: api.php?id=4
            $stmt = $pdo->prepare("SELECT * FROM products WHERE id = ?");
            $stmt->execute([$id]);
            $product = $stmt->fetch();
            
            if ($product) {
                echo json_encode($product);
            } else {
                http_response_code(404);
                echo json_encode(["error" => "Prodotto non trovato"]);
            }
        } else {
            // Caso totale: api.php
            $stmt = $pdo->query("SELECT * FROM products");
            $products = $stmt->fetchAll();
            echo json_encode($products);
        }
        break;

    // POST: Inserisci un nuovo prodotto
    case 'POST':
        $input = json_decode(file_get_contents('php://input'), true);//trasforma oggetti json in array associativi PHP
        
        if (isset($input['name']) && isset($input['price'])) {
            $stmt = $pdo->prepare("INSERT INTO products (name, price) VALUES (?, ?)");
            $stmt->execute([$input['name'], $input['price']]);
            $nuovoId = $pdo->lastInsertId();
            
            http_response_code(201); 
            echo json_encode([
                "status" => "Creato",
                "id" => $nuovoId,
                "name" => $input['name'],
                "price" => $input['price']
            ]);
        } else {
            http_response_code(400);
            echo json_encode(["error" => "Dati incompleti (richiesti 'name' e 'price')"]);
        }
        break;

    // PUT: Modifica un prodotto esistente
    case 'PUT':
        // Anche per la modifica l'ID viene passato come ?id=X
        if (!$id) {
            http_response_code(400);
            echo json_encode(["error" => "ID del prodotto mancante nell'URL (usa ?id=X)"]);
            break;
        }
        
        $input = json_decode(file_get_contents('php://input'), true);
        
        if (isset($input['name']) && isset($input['price'])) {
            $stmt = $pdo->prepare("UPDATE products SET name = ?, price = ? WHERE id = ?");
            $stmt->execute([$input['name'], $input['price'], $id]);
            
            echo json_encode([
                "status" => "Aggiornato", 
                "id" => $id,
                "name" => $input['name'],
                "price" => $input['price']
            ]);
        } else {
            http_response_code(400);
            echo json_encode(["error" => "Dati incompleti per l'aggiornamento"]);
        }
        break;

    // DELETE: Rimuovi un prodotto
    case 'DELETE':
        // Anche per l'eliminazione l'ID viene passato come ?id=X
        if (!$id) {
            http_response_code(400);
            echo json_encode(["error" => "ID del prodotto mancante nell'URL (usa ?id=X)"]);
            break;
        }
        
        $checkStmt = $pdo->prepare("SELECT id FROM products WHERE id = ?");
        $checkStmt->execute([$id]);
        
        if ($checkStmt->fetch()) {
            $stmt = $pdo->prepare("DELETE FROM products WHERE id = ?");
            $stmt->execute([$id]);
            echo json_encode(["status" => "Eliminato", "id" => $id]);
        } else {
            http_response_code(404);
            echo json_encode(["error" => "Impossibile eliminare: prodotto non trovato"]);
        }
        break;

    default:
        http_response_code(405);
        echo json_encode(["error" => "Metodo HTTP non consentito"]);
        break;
}
?>