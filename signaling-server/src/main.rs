// LINKCTRL Signaling Server
// WebSocket-based signaling server for WebRTC peer connections
// Handles offer/answer exchange, ICE candidate transport, pairing codes, and connection management
// Includes: connection notifications, stranger kick/disconnect feature, session monitoring

use futures::{sink::SinkExt, stream::StreamExt};
use log::{info, warn, error, debug};
use serde::{Serialize, Deserialize};
use serde_json;
use std::collections::HashMap;
use std::sync::Arc;
use tokio::net::TcpListener;
use tokio::sync::Mutex;
use tokio::sync::OnceCell;
use tungstenite::{accept, Message, WebSocket};

// ============================================================
// Global State
// ============================================================

/// Global connection manager, initialized once at startup
static CONNECTION_MANAGER: OnceCell<Arc<Mutex<ConnectionManager>>> = OnceCell::new();

/// Get the global connection manager
fn get_connection_manager() -> Arc<Mutex<ConnectionManager>> {
    CONNECTION_MANAGER.get().expect("Connection manager not initialized").clone()
}

// Initialize the connection manager (called once at startup)
fn init_connection_manager() {
    CONNECTION_MANAGER
        .set(Arc::new(Mutex::new(ConnectionManager::new())))
        .expect("Failed to initialize connection manager");
}

// Connection manager structure
struct ConnectionManager {
    /// Map of connection ID -> WebSocket
    connections: HashMap<String, tungstenite::WebSocket<tokio::net::tcp::std::TcpStream>>,
    /// Map of connection ID -> device ID
    device_ids: HashMap<String, String>,
    /// Map of device ID -> connection ID (for lookup by device)
    device_to_conn: HashMap<String, String>,
    /// Map of connection ID -> pairing status
    connection_status: HashMap<String, bool>, // true = connected, false = paired only
}

impl ConnectionManager {
    fn new() -> Self {
        Self {
            connections: HashMap::new(),
            device_ids: HashMap::new(),
            device_to_conn: HashMap::new(),
            connection_status: HashMap::new(),
        }
    }

    /// Add a new WebSocket connection
    fn add_connection(&mut self, id: String, ws: tungstenite::WebSocket<tokio::net::tcp::std::TcpStream>, device_id: String) {
        self.connections.insert(id.clone(), ws);
        self.device_ids.insert(id.clone(), device_id.clone());
        self.device_to_conn.insert(device_id, id);
        self.connection_status.insert(id, false); // Initially not connected (paired only)
        info!("New signaling connection from device: {}", device_id);
    }

    /// Remove a connection
    fn remove_connection(&mut self, id: &str) {
        if let Some(device_id) = self.device_ids.remove(id) {
            self.device_to_conn.remove(&device_id);
        }
        self.connections.remove(id);
    }

    /// Get connection by device ID
    fn get_connection_id(&self, device_id: &str) -> Option<String> {
        self.device_to_conn.get(device_id).cloned()
    }

    /// Send message to specific device
    fn send_to_device(&self, device_id: &str, message: &str) -> Result<(), String> {
        if let Some(conn_id) = self.get_connection_id(device_id) {
            if let Some(ws) = self.connections.get(&conn_id) {
                ws.send(Message::Text(message.to_string()))
                    .map_err(|e| format!("Failed to send: {}", e))?;
                Ok(())
            } else {
                Err("WebSocket connection lost".to_string())
            }
        } else {
            Err("Device not found".to_string())
        }
    }

    /// Broadcast to all connections
    fn broadcast(&self, message: &str) {
        for (_, ws) in &self.connections {
            let _ = ws.send(Message::Text(message.to_string()));
        }
    }

    /// Mark a connection as connected
    fn mark_connected(&mut self, conn_id: &str) {
        self.connection_status.insert(conn_id.to_string(), true);
    }

    /// Mark a connection as disconnected
    fn mark_disconnected(&mut self, conn_id: &str) {
        self.connection_status.insert(conn_id.to_string(), false);
    }

    /// Check if device is connected
    fn is_connected(&self, device_id: &str) -> bool {
        self.get_connection_id(device_id)
            .and_then(|conn_id| self.connection_status.get(&conn_id))
            .copied()
            .unwrap_or(false)
    }

    /// Get all connected device IDs
    fn get_connected_devices(&self) -> Vec<String> {
        self.device_ids.values()
            .cloned()
            .filter(|&did| self.is_connected(did))
            .collect()
    }
}

// ============================================================
// Signaling Message Types
// ============================================================

/// WebSocket signaling message types
#[derive(Debug, Clone, Serialize, Deserialize)]
pub enum SignalingMessage {
    /// Offer SDP for peer connection establishment
    Offer {
        from: String,
        sdp: String,
        type_: String,
    },
    /// Answer SDP for peer connection establishment
    Answer {
        from: String,
        sdp: String,
        type_: String,
    },
    /// ICE candidate for NAT traversal
    ICECandidate {
        from: String,
        candidate: String,
        sdp_mid: Option<String>,
        sdp_mline_index: u32,
    },
    /// Pairing code verification
    PairingCode {
        code: String,
        device_id: String,
        expires_at: u64,
    },
    /// Connection status notification
    ConnectionStatus {
        from: String,
        connected: bool,
        device_id: String,
    },
    /// File transfer signaling
    FileTransfer {
        from: String,
        transfer_id: String,
        action: String, // start, progress, complete, cancel
        filename: String,
        size: u64,
    },
    /// **NEW**: Owner-initiated disconnect / kick command
    /// Sent by the device owner to terminate a stranger's remote session
    DisconnectRequest {
        from: String,      // The owner's device ID
        target: String,    // The stranger's device ID to kick
        reason: String,    // Reason for disconnection
    },
    /// Disconnect acknowledgment
    DisconnectAck {
        request_id: String,
        success: bool,
        message: String,
    },
}

// ============================================================
// Signal Handler
// ============================================================

/// Process an incoming signaling message
async fn handle_message(
    msg: &str,
    ws: &tokio::websocket::WebSocket<tokio::net::tcp::std::TcpStream>,
    cm: std::sync::MutexGuard<ConnectionManager>,
) -> Result<(), String> {
    let parsed: SignalingMessage = serde_json::from_str(msg)
        .map_err(|e| format!("Failed to parse signaling message: {}", e))?;

    match parsed {
        SignalingMessage::Offer { from, sdp, type: _ } => {
            info!("Received Offer from {}", from);
            // In a full implementation, would create/answer offer
            let response = serde_json::to_string(&SignalingMessage::Answer {
                from: "server".to_string(),
                sdp: sdp.clone(),
                type_: "answer".to_string(),
            }).map_err(|e| format!("Failed to serialize: {}", e))?;
            ws.text(response).map_err(|e| format!("Failed to send: {}", e))?;
            Ok(())
        }

        SignalingMessage::Answer { from, sdp, type: _ } => {
            info!("Received Answer from {}", from);
            Ok(())
        }

        SignalingMessage::ICECandidate { from, candidate, sdp_mid, sdp_mline_index } => {
            info!("Received ICE candidate from {}", from);
            Ok(())
        }

        SignalingMessage::PairingCode { code, device_id, expires_at } => {
            // Pairing code verification handled separately
            // For now, just acknowledge
            let response = serde_json::to_string(&SignalingMessage::ConnectionStatus {
                from: "server".to_string(),
                connected: true,
                device_id,
            }).map_err(|e| format!("Failed to serialize: {}", e))?;
            // Send via the connection manager's method
            let cm_lock = CONNECTION_MANAGER.get().expect("CM not init").lock().await;
            cm_lock.send_to_device(&device_id, &response)?;
            Ok(())
        }

        SignalingMessage::ConnectionStatus { from, connected, device_id } => {
            info!("Connection status from {}: {}", from, connected);
            // Mark the device as connected
            {
                let mut cm_lock = CONNECTION_MANAGER.get().expect("CM not init").lock().await;
                cm_lock.mark_connected(from.clone());
                info!("Device {} now marked as connected", from);
            }
            Ok(())
        }

        SignalingMessage::FileTransfer { from, transfer_id, action, filename, size } => {
            info!("File transfer {} from {}: {} ({})", action, from, filename, size);
            Ok()
        }

        // **NEW**: Owner-initiated disconnect / kick command
        SignalingMessage::DisconnectRequest { from, target, reason } => {
            info!("Disconnect request from {} to kick {}: {}", from, target, reason);
            
            // Get the connection manager lock
            let cm_lock = CONNECTION_MANAGER.get().expect("CM not init").lock().await;
            
            // Find the target device's connection
            if let Some(target_conn_id) = cm_lock.get_connection_id(&target) {
                // Mark the target as disconnected
                cm_lock.mark_disconnected(&target_conn_id);
                
                // Send disconnect acknowledgment to the owner
                let ack = serde_json::to_string(&SignalingMessage::DisconnectAck {
                    request_id: format!("kick_{}_{}", from, target),
                    success: true,
                    message: format!("Stranger kicked: {}", reason),
                }).map_err(|e| format!("Failed to serialize ack: {}", e))?;
                
                // Send the ack back to the owner (from device)
                if let Some(owner_conn_id) = cm_lock.get_connection_id(&from) {
                    if let Some(ws) = cm_lock.connections.get(&owner_conn_id) {
                        ws.text(ack).map_err(|e| format!("Failed to send ack: {}", e))?;
                    }
                }
                
                // Also send notification to the target device that it's being kicked
                if let Some(target_ws) = cm_lock.connections.get(&target_conn_id) {
                    let notify = serde_json::to_string(&SignalingMessage::ConnectionStatus {
                        from: "system".to_string(),
                        connected: false,
                        device_id: target,
                    }).map_err(|e| format!("Failed to serialize notify: {}", e))?;
                    target_ws.text(notify).ok();
                }
                
                info!("Stranger {} has been kicked by {}", target, from);
            } else {
                // Target device not found or not connected
                let ack = serde_json::to_string(&SignalingMessage::DisconnectAck {
                    request_id: format!("kick_{}_{}", from, target),
                    success: false,
                    message: format!("Target device {} not found or already disconnected", target),
                }).map_err(|e| format!("Failed to serialize ack: {}", e))?;
                
                // Send ack to owner
                if let Some(owner_conn_id) = cm_lock.get_connection_id(&from) {
                    if let Some(ws) = cm_lock.connections.get(&owner_conn_id) {
                        ws.text(ack).ok();
                    }
                }
            }
            
            Ok(())
        }

        SignalingMessage::DisconnectAck { .. } => {
            // Handle disconnect acknowledgment
            Ok(())
        }
    }
}

// ============================================================
// Signaling Server
// ============================================================

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    // Initialize modules
    init_pairing_store();
    init_connection_manager();
    
    env_logger::init();
    info!("LINKCTRL Signaling Server starting...");

    // Bind to address
    let listener = TcpListener::bind("0.0.0.0:8080").await?;
    info!("Signaling server listening on ws://0.0.0.0:8080");

    loop {
        let (stream, addr) = listener.accept().await?;
        info!("New signaling connection from {}", addr);

        // Upgrade to WebSocket
        let (ws, _) = accept(stream).await.map_err(|e| {
            error!("WebSocket upgrade failed: {}", e);
            e
        })?;

        // Generate a unique connection ID
        use rand::Rng;
        let conn_id: String = rand::thread_rng().gen::<u32>().to_string();
        
        // We don't have a device ID yet, will be set during pairing
        let device_id = format!("device_{}", conn_id);

        // Add connection to manager
        let mut cm = get_connection_manager().lock().await;
        cm.add_connection(conn_id.clone(), ws, device_id.clone());

        // Spawn a task to handle messages from this connection
        let cm_for_task = get_connection_manager().clone();

        tokio::spawn(async move {
            while let Some(result) = ws.next().await {
                match result {
                    Ok(Message::Text(text)) => {
                        // Handle the message
                        let cm_lock = get_connection_manager().lock().await;
                        if let Err(e) = handle_message(&text, &ws, cm_lock).await {
                            warn!("Message handling error: {}", e);
                        }
                    }
                    Ok(Message::Binary(_)) => {
                        // Ignore binary messages
                    }
                    Err(e) => {
                        warn!("WebSocket error: {}", e);
                        break;
                    }
                }
            }

            // Clean up connection
            let cm_lock = get_connection_manager().lock().await;
            cm_lock.remove_connection(&conn_id);
            drop(cm_lock);
        });
    }
}