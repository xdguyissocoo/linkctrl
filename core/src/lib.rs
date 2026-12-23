// LINKCTRL Core Services
// Bridge between Flutter UI and Rust networking/backend functionality
// Provides platform-agnostic APIs for pairing, remote desktop, file transfer, etc.

use serde::{Serialize, Deserialize};
use serde_json;
use log::{info, warn, error, debug};
use std::sync::Mutex;
use std::time::{SystemTime, UNIX_EPOCH};

// ============================================================
// Data Models
// ============================================================

/// Represents a paired/connected device
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct DeviceInfo {
    /// Unique device identifier
    pub id: String,
    /// Human-readable device name
    pub name: String,
    /// Platform (windows, linux, macos, android)
    pub platform: String,
    /// Connection status
    pub is_connected: bool,
    /// Last seen timestamp
    pub last_seen: u64,
    /// Device capabilities
    pub capabilities: Vec<String>,
}

/// Pairing code information
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct PairingCode {
    /// The 6-digit code
    pub code: String,
    /// Associated device ID
    pub device_id: String,
    /// Creation timestamp
    pub created_at: u64,
    /// Expiration timestamp (2 minutes from creation)
    pub expires_at: u64,
    /// Whether code has been used
    pub used: bool,
}

/// Connection status
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub enum ConnectionStatus {
    /// Not paired with any device
    NotPaired,
    /// Paired but not connected
    Paired,
    /// Connected and active
    Connected,
    /// Connecting in progress
    Connecting,
    /// Connection error
    Error(String),
}

/// Remote desktop streaming configuration
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StreamingConfig {
    /// Resolution setting
    pub resolution: StreamingResolution,
    /// Quality setting
    pub quality: StreamingQuality,
    /// Whether audio is enabled
    pub audio_enabled: bool,
}

/// Streaming resolution options
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub enum StreamingResolution {
    Low,    // 480p
    Medium, // 720p
    High,   // 1080p
    Auto,   // Auto-detect
}

/// Streaming quality options
#[derive(Debug, Clone, PartialEq, Serialize, Deserialize)]
pub enum StreamingQuality {
    Low,
    Medium,
    High,
}

/// File transfer information
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TransferInfo {
    /// Unique transfer identifier
    pub transfer_id: String,
    /// Filename
    pub filename: String,
    /// Direction: 'to_desktop' or 'to_android'
    pub direction: String,
    /// Transfer progress (0.0 to 1.0)
    pub progress: f64,
    /// Whether transfer is complete
    pub is_complete: bool,
    /// Whether transfer can be cancelled
    pub can_cancel: bool,
    /// File size in bytes
    pub size: u64,
}

/// Clipboard data payload
#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ClipboardData {
    /// The text content
    pub text: String,
    /// Whether it's a plain text or rich content
    pub is_rich: bool,
    /// Source device ID
    pub source_device: String,
}

// ============================================================
// Core Service Trait
// ============================================================

/// Trait defining the core services interface
pub trait LinkctrlCoreServices: Send + Sync + 'static {
    /// Get the current connection status
    fn get_connection_status(&self) -> ConnectionStatus;
    
    /// Get list of paired devices
    fn get_paired_devices(&self) -> Vec<DeviceInfo>;
    
    /// Generate a new pairing code
    fn generate_pairing_code(&self) -> PairingCode;
    
    /// Verify a pairing code
    fn verify_pairing_code(&self, code: &str, device_id: &str) -> bool;
    
    /// Connect to a remote device
    fn connect_to_device(&self, device_id: &str) -> Result<(), String>;
    
    /// Disconnect from current device
    fn disconnect_from_device(&self);
    
    /// Start remote desktop streaming
    fn start_streaming(&self, config: &StreamingConfig) -> Result<(), String>;
    
    /// Stop remote desktop streaming
    fn stop_streaming(&self);
    
    /// Send file to remote device
    fn send_file(&self, file_path: &str, device_id: &str) -> Result<TransferInfo, String>;
    
    /// Receive/accept file from remote device
    fn accept_file(&self, transfer_id: &str) -> Result<TransferInfo, String>;
    
    /// Cancel an ongoing file transfer
    fn cancel_transfer(&self, transfer_id: &str);
    
    /// Synchronize clipboard data
    fn sync_clipboard(&self, data: &ClipboardData) -> Result<(), String>;
    
    /// Get streaming configuration
    fn get_streaming_config(&self) -> StreamingConfig;
    
    /// Update streaming configuration
    fn update_streaming_config(&self, config: &StreamingConfig);
    
    /// Get platform-specific information
    fn get_platform_info(&self) -> String;
}

// ==========================================================//
// Flutter Implementation
// ============================================================

/// Flutter-side implementation of core services
/// This module connects the Dart/Flutter UI to the Rust backend
pub struct FlutterCoreServices {
    /// Current connection status
    status: Mutex<ConnectionStatus>,
    /// Paired devices list
    paired_devices: Mutex<Vec<DeviceInfo>>,
    /// Current streaming config
    streaming_config: Mutex<StreamingConfig>,
    /// Active transfer IDs
    active_transfers: Mutex<Vec<String>>,
}

impl FlutterCoreServices {
    /// Create a new FlutterCoreServices instance
    pub fn new() -> Self {
        // Initialize with default status
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_secs();
        
        Self {
            status: Mutex::new(ConnectionStatus::NotPaired),
            paired_devices: Mutex::new(vec![]),
            streaming_config: Mutex::new(StreamingConfig {
                resolution: StreamingResolution::Medium,
                quality: StreamingQuality::High,
                audio_enabled: false,
            }),
            active_transfers: Mutex::new(vec![]),
        }
    }
}

impl LinkctrlCoreServices for FlutterCoreServices {
    fn get_connection_status(&self) -> ConnectionStatus {
        *self.status.lock().unwrap()
    }

    fn get_paired_devices(&self) -> Vec<DeviceInfo> {
        self.paired_devices.lock().unwrap().clone()
    }

    fn generate_pairing_code(&self) -> PairingCode {
        use rand::Rng;
        let code: u32 = rand::thread_rng().gen_range(100000..999999);
        let code_str = code.to_string();
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_secs();
        let expires_at = now + 120; // 2 minutes
        
        let pairing_code = PairingCode {
            code: code_str.clone(),
            device_id: "android_device".to_string(),
            created_at: now,
            expires_at,
            used: false,
        };
        
        *self.status.lock().unwrap() = ConnectionStatus::Paired;
        
        pairing_code
    }

    fn verify_pairing_code(&self, code: &str, device_id: &str) -> bool {
        // In a full implementation, would verify against the backend
        // For now, check basic format
        if code.len() != 6 {
            return false;
        }
        
        let code_chars: Vec<char> = code.chars().collect();
        code_chars.iter().all(|c| c.is_ascii_digit())
    }

    fn connect_to_device(&self, device_id: &str) -> Result<(), String> {
        info!("Connecting to device: {}", device_id);
        *self.status.lock().unwrap() = ConnectionStatus::Connecting;
        
        // Simulate connection - in real implementation would use WebRTC
        // After a short delay, would transition to Connected or Error
        *self.status.lock().unwrap() = ConnectionStatus::Connected;
        
        // Add device to paired list
        let mut devices = self.paired_devices.lock().unwrap();
        if !devices.iter().any(|d| d.id == device_id) {
            devices.push(DeviceInfo {
                id: device_id.to_string(),
                name: format!("Device {}", device_id),
                platform: "unknown".to_string(),
                is_connected: true,
                last_seen: SystemTime::now()
                    .duration_since(UNIX_EPOCH)
                    .unwrap()
                    .as_secs(),
                capabilities: vec!["remote-desktop", "file-transfer", "clipboard-sync"].to_vec(),
            });
        }
        
        Ok(())
    }

    fn disconnect_from_device(&self) {
        info!("Disconnecting from device");
        *self.status.lock().unwrap() = ConnectionStatus::NotPaired;
        
        // Clear paired devices list
        let mut devices = self.paired_devices.lock().unwrap();
        devices.clear();
        
        // Cancel active transfers
        let mut transfers = self.active_transfers.lock().unwrap();
        for transfer_id in transfers.drain(..) {
            // Would cancel the actual transfer
        }
    }

    fn start_streaming(&self, config: &StreamingConfig) -> Result<(), String> {
        info!("Starting streaming with config: {:?}", config);
        *self.status.lock().unwrap() = ConnectionStatus::Connected;
        *self.streaming_config.lock().unwrap() = config.clone();
        Ok(())
    }

    fn stop_streaming(&self) {
        info!("Stopping streaming");
        *self.status.lock().unwrap() = ConnectionStatus::Paired;
        *self.streaming_config.lock().unwrap() = StreamingConfig {
            resolution: StreamingResolution::Medium,
            quality: StreamingQuality::High,
            audio_enabled: false,
        };
    }

    fn send_file(&self, file_path: &str, device_id: &str) -> Result<TransferInfo, String> {
        info!("Sending file: {} to {}", file_path, device_id);
        
        let transfer_id = format!("transfer_{}_{}", device_id, std::process::id());
        
        let transfer_info = TransferInfo {
            transfer_id: transfer_id.clone(),
            filename: file_path.to_string(),
            direction: "to_android".to_string(),
            progress: 0.0,
            is_complete: false,
            can_cancel: true,
            size: 0,
        };
        
        let mut transfers = self.active_transfers.lock().unwrap();
        transfers.push(transfer_id);
        
        Ok(transfer_info)
    }

    fn accept_file(&self, transfer_id: &str) -> Result<TransferInfo, String> {
        info!("Accepting file transfer: {}", transfer_id);
        
        if let Ok(mut transfers) = self.active_transfers.try_lock() {
            if !transfers.contains(&transfer_id.to_string()) {
                return Err("Transfer not found".to_string());
            }
        }
        
        Ok(TransferInfo {
            transfer_id: transfer_id.to_string(),
            filename: "unknown".to_string(),
            direction: "to_desktop".to_string(),
            progress: 0.0,
            is_complete: false,
            can_cancel: true,
            size: 0,
        })
    }

    fn cancel_transfer(&self, transfer_id: &str) {
        info!("Cancelling transfer: {}", transfer_id);
        
        let mut transfers = self.active_transfers.lock().unwrap();
        transfers.retain(|id| id != &transfer_id.to_string());
    }

    fn sync_clipboard(&self, data: &ClipboardData) -> Result<(), String> {
        info!("Syncing clipboard: {}...", data.text.chars().take(20).collect::<String>());
        Ok(())
    }

    fn get_streaming_config(&self) -> StreamingConfig {
        self.streaming_config.lock().unwrap().clone()
    }

    fn update_streaming_config(&self, config: &StreamingConfig) {
        *self.streaming_config.lock().unwrap() = config.clone();
    }

    fn get_platform_info(&self) -> String {
        "LINKCTRL".to_string()
    }
}

// ==========================================================//
// Module Export
// ==========================================================//

/// Initialize the core services
pub fn init_core_services() -> Box<dyn LinkctrlCoreServices> {
    Box::new(FlutterCoreServices::new())
}

/// Get device ID (platform-specific)
pub fn get_device_id() -> String {
    // In a real implementation, this would use platform-specific UUID generation
    // For Android: use ANDROID_ID
    // For desktop: use hardware UUID
    format!("linkctrl_{}", unsafe { std::ptr::null::<()>() as u64 })
}

// Convenience macros for common operations
macro_rules! with_guard {
    ($self:ident, $guard:ident, $field:ident) => {
        let $guard = $self.$field.lock().unwrap();
        $field
    };
}

macro_rules! update_status {
    ($self:ident, $new_status:expr) => {
        *$self.status.lock().unwrap() = $new_status;
    };
}

// Export for use in Flutter bindings
#[cfg(feature = "flutter")]
pub mod flutter {
    use super::*;
    
    /// Platform channel for Rust-Flutter communication
    pub struct PlatformChannel {
        /// Method channel name
        channel_name: String,
        /// Flutter method channel
        #[allow(unused)]
        method_channel: flutter::MethodChannel,
    }
    
    impl PlatformChannel {
        pub fn new(channel_name: &str) -> Self {
            Self {
                channel_name: channel_name.to_string(),
                // method_channel: flutter::MethodChannel::new(channel_name),
            }
        }
        
        /// Call a method on the Flutter side
        pub fn call_method<T: for<'de> serde::Deserialize<'de>>(
            &self,
            method: &str,
            args: &str,
        ) -> Result<T, String> {
            // In a full implementation, would use MethodChannel::invokeMethod
            Ok(serde_json::from_str(args).unwrap_or_default())
        }
    }
}