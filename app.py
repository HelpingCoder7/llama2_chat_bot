import os
import torch
from flask import Flask, request, jsonify, render_template
from transformers import AutoModelForCausalLM, AutoTokenizer, pipeline, logging, BitsAndBytesConfig
from peft import PeftModel
import logging as log_module

# Configure logging
logging.set_verbosity_error()
log_module.basicConfig(level=log_module.INFO)
logger = log_module.getLogger(__name__)

app = Flask(__name__)

# System instruction for the medical AI
SYSTEM_INSTRUCTION = (
    "You are a medical AI assistant. "
    "Read the clinical request and answer clearly in natural language. "
    "If you don't know the answer, just say that you don't know, don't try to make up an answer. "
    "If you can give medicine information then provide it. "
    "Explain the topic as you are talking to the patient"
)

# Model configuration
NEW_MODEL_PATH = "llama-2-medi_ai"
BASE_MODEL_NAME = "NousResearch/Llama-2-7b-chat-hf"

# Global variables to store model and tokenizer
model = None
tokenizer = None
text_generator = None


def load_model():
    """Load the model and tokenizer"""
    global model, tokenizer, text_generator
    
    logger.info("Loading tokenizer...")
    tokenizer = AutoTokenizer.from_pretrained(BASE_MODEL_NAME)
    
    logger.info("Configuring quantization...")
    compute_dtype = getattr(torch, "float16")
    quant_config = BitsAndBytesConfig(
        load_in_8bit=True,
        bnb_4bit_quant_type="nf4",
        bnb_4bit_compute_dtype=compute_dtype,
        bnb_4bit_use_double_quant=False,
        
    )
    
    logger.info("Loading base model with quantization...")
    base_model = AutoModelForCausalLM.from_pretrained(
        BASE_MODEL_NAME,
        quantization_config=quant_config,
        device_map="auto",
        offload_state_dict=True,
        load_in_8bit=True,
        # load_in_8bit_fp32_cpu_offload=True
    )
    
    logger.info("Loading PEFT adapters...")
    model = PeftModel.from_pretrained(base_model, NEW_MODEL_PATH)
    
    logger.info("Merging adapters with base model...")
    model = model.merge_and_unload()
    model.eval()
    
    logger.info("Creating text generation pipeline...")
    text_generator = pipeline(
        "text-generation",
        model=model,
        tokenizer=tokenizer,
        torch_dtype=torch.float16,
        device_map="auto",
    )
    
    logger.info("Model loaded successfully!")
    return True


def generate_response(user_query, max_length=500):
    """Generate a response using the loaded model"""
    try:
        # Create messages for the chat template
        messages = [
            {"role": "system", "content": SYSTEM_INSTRUCTION},
            {"role": "user", "content": user_query}
        ]
        
        # Apply the chat template
        prompt = tokenizer.apply_chat_template(
            messages, 
            tokenize=False, 
            add_generation_prompt=True
        )
        
        # Generate response
        sequences = text_generator(
            prompt,
            do_sample=True,
            top_k=10,
            num_return_sequences=1,
            eos_token_id=tokenizer.eos_token_id,
            max_length=max_length,
        )
        
        # Extract the generated text
        generated_text = sequences[0]['generated_text']
        
        # Find and extract response after [/INST]
        start_index = generated_text.find('[/INST]')
        if start_index != -1:
            response = generated_text[start_index + len('[/INST]'):].strip()
        else:
            response = generated_text.strip()
        
        return response
    
    except Exception as e:
        logger.error(f"Error generating response: {str(e)}")
        return f"Error: {str(e)}"


@app.route('/')
def home():
    """Render the chat interface"""
    return render_template('chat.html')


@app.route('/api/health', methods=['GET'])
def health():
    """Health check endpoint"""
    return jsonify({
        "status": "healthy",
        "model_loaded": model is not None
    }), 200


@app.route('/api/chat', methods=['POST'])
def chat():
    """Handle chat requests"""
    try:
        data = request.get_json()
        
        if not data or 'message' not in data:
            return jsonify({"error": "Missing 'message' field"}), 400
        
        user_message = data['message'].strip()
        
        if not user_message:
            return jsonify({"error": "Message cannot be empty"}), 400
        
        # Generate response
        response = generate_response(user_message)
        
        return jsonify({
            "user_message": user_message,
            "bot_response": response,
            "status": "success"
        }), 200
    
    except Exception as e:
        logger.error(f"Error in chat endpoint: {str(e)}")
        return jsonify({"error": str(e)}), 500


@app.route('/api/chat/stream', methods=['POST'])
def chat_stream():
    """Stream chat responses (for real-time chat)"""
    try:
        data = request.get_json()
        
        if not data or 'message' not in data:
            return jsonify({"error": "Missing 'message' field"}), 400
        
        user_message = data['message'].strip()
        
        if not user_message:
            return jsonify({"error": "Message cannot be empty"}), 400
        
        # Generate response (for now, we'll return the full response)
        # In a production app, you might implement true streaming here
        response = generate_response(user_message)
        
        return jsonify({
            "user_message": user_message,
            "bot_response": response,
            "status": "success"
        }), 200
    
    except Exception as e:
        logger.error(f"Error in stream endpoint: {str(e)}")
        return jsonify({"error": str(e)}), 500


if __name__ == '__main__':
    # Load model on startup
    try:
        load_model()
        logger.info("Starting Flask application...")
        app.run(
            host='0.0.0.0',
            port=5000,
            debug=False,
            threaded=True
        )
    except Exception as e:
        logger.error(f"Failed to start application: {str(e)}")
        exit(1)
