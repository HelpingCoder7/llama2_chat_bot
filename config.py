"""
Configuration file for Medical AI Chat Application
"""

import os
from dataclasses import dataclass
from typing import Optional


@dataclass
class ModelConfig:
    """Model configuration"""
    base_model_name: str = "NousResearch/Llama-2-7b-chat-hf"
    new_model_path: str = "llama-2-medi_ai"
    max_length: int = 500
    min_length: int = 10
    
    # Generation parameters
    do_sample: bool = True
    top_k: int = 10
    top_p: float = 0.95
    temperature: float = 0.7
    repetition_penalty: float = 1.2
    
    # Quantization
    load_in_4bit: bool = True
    bnb_4bit_quant_type: str = "nf4"
    bnb_4bit_use_double_quant: bool = False
    
    # Device
    device_map: str = "auto"
    offload_state_dict: bool = True


@dataclass
class AppConfig:
    """Application configuration"""
    host: str = "0.0.0.0"
    port: int = int(os.getenv("PORT", 5000))
    debug: bool = False
    threaded: bool = True
    
    # Request timeout (in seconds)
    request_timeout: int = 300
    
    # Maximum request size (in bytes)
    max_content_length: int = 16 * 1024 * 1024  # 16MB
    
    # CORS settings
    enable_cors: bool = True
    cors_origins: list = None
    
    def __post_init__(self):
        if self.cors_origins is None:
            self.cors_origins = ["*"]


@dataclass
class LogConfig:
    """Logging configuration"""
    level: str = "INFO"
    format: str = "%(asctime)s - %(name)s - %(levelname)s - %(message)s"
    log_file: Optional[str] = "app.log"


@dataclass
class SystemInstructions:
    """System instructions for different use cases"""
    
    MEDICAL_ASSISTANT = (
        "You are a medical AI assistant. "
        "Read the clinical request and answer clearly in natural language. "
        "If you don't know the answer, just say that you don't know, don't try to make up an answer. "
        "If you can give medicine information then provide it. "
        "Explain the topic as you are talking to the patient."
    )
    
    GENERAL_MEDICAL = (
        "You are a helpful medical information assistant. "
        "Provide accurate, helpful medical information based on your knowledge. "
        "Always remind users that you are an AI and not a substitute for professional medical advice. "
        "When uncertain, recommend consulting healthcare professionals."
    )
    
    SYMPTOM_CHECKER = (
        "You are a medical symptom information assistant. "
        "Listen carefully to the patient's symptoms and provide general information about possible conditions. "
        "Always emphasize the importance of professional medical evaluation. "
        "List potential conditions and recommend appropriate medical professionals to consult."
    )


class Config:
    """Main configuration class"""
    
    # Model settings
    MODEL = ModelConfig()
    
    # Application settings
    APP = AppConfig()
    
    # Logging settings
    LOG = LogConfig()
    
    # System instructions
    SYSTEM_INSTRUCTIONS = SystemInstructions()
    
    @classmethod
    def get_system_instruction(cls, instruction_type: str = "MEDICAL_ASSISTANT") -> str:
        """Get system instruction by type"""
        return getattr(cls.SYSTEM_INSTRUCTIONS, instruction_type, cls.SYSTEM_INSTRUCTIONS.MEDICAL_ASSISTANT)
    
    @classmethod
    def to_dict(cls) -> dict:
        """Convert configuration to dictionary"""
        return {
            "model": cls.MODEL.__dict__,
            "app": cls.APP.__dict__,
            "log": cls.LOG.__dict__,
        }


# Environment-specific configurations
class DevelopmentConfig(Config):
    """Development configuration"""
    APP = AppConfig(debug=True, threaded=True)
    LOG = LogConfig(level="DEBUG")


class ProductionConfig(Config):
    """Production configuration"""
    APP = AppConfig(debug=False, threaded=True)
    LOG = LogConfig(level="INFO")


class TestingConfig(Config):
    """Testing configuration"""
    APP = AppConfig(port=5001, debug=True)
    LOG = LogConfig(level="DEBUG")


def get_config(env: str = None) -> Config:
    """Get configuration based on environment"""
    if env is None:
        env = os.getenv("FLASK_ENV", "production")
    
    configs = {
        "development": DevelopmentConfig,
        "production": ProductionConfig,
        "testing": TestingConfig,
    }
    
    return configs.get(env, ProductionConfig)


# Export default config
config = get_config()
