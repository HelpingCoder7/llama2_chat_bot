import os
import torch
from transformers import AutoModelForCausalLM, AutoTokenizer, pipeline, logging,BitsAndBytesConfig
from peft import PeftModel # Import PeftModel for loading adapters

# Redefine SYSTEM_INSTRUCTION for inference if not already in scope
SYSTEM_INSTRUCTION = (
    "You are a medical AI assistant. "
    "Read the clinical request and answer clearly in natural language."
    "If you don't know the answer, just say that you don't know, don't try to make up an answer."
    "if you can give medecine information then provide it."
    "Explain the topic as you are talking to the patient"
)

# Specify the path where the fine-tuned model and tokenizer are saved
new_model_path = "llama-2-medi_ai"
# Define the base model name, as it's needed for loading with quantization
base_model_name = "NousResearch/Llama-2-7b-chat-hf"


# Load the fine-tuned tokenizer
tokenizer = AutoTokenizer.from_pretrained(new_model_path)

# Re-define the BitsAndBytesConfig as it was used during training
compute_dtype = getattr(torch, "float16")
quant_config = BitsAndBytesConfig(
    load_in_4bit=True,
    bnb_4bit_quant_type="nf4",
    bnb_4bit_compute_dtype=compute_dtype,
    bnb_4bit_use_double_quant=False,
)

# Load the base model with the quantization configuration
base_model = AutoModelForCausalLM.from_pretrained(
    base_model_name,
    quantization_config=quant_config,
    device_map="auto",
    offload_folder=offload_dir, # Specify an offload folder for potential CPU/disk offloading
    offload_state_dict=True # To allow the model's state dictionary to be offloaded if needed
)

# Load the PEFT adapters from your fine-tuned model path
model = PeftModel.from_pretrained(base_model, new_model_path)

# Merge the LoRA layers with the base model for efficient inference
model = model.merge_and_unload()

# Ensure the model is in evaluation mode
model.eval()

# Define a new prompt
query = "What is pcod"
# Create messages for the chat template
messages = [
    {"role": "system", "content": SYSTEM_INSTRUCTION},
    {"role": "user", "content": query}
]

# Apply the chat template
prompt = tokenizer.apply_chat_template(messages, tokenize=False, add_generation_prompt=True)

# Create a pipeline for text generation
pipeline = pipeline(
    "text-generation",
    model=model,
    tokenizer=tokenizer,
    torch_dtype=torch.float16, # This refers to the dtype used by the pipeline, not necessarily the model's loaded dtype
    device_map="auto",
)

# Generate a response
sequences = pipeline(
    prompt,
    do_sample=True,
    top_k=10,
    num_return_sequences=1,
    eos_token_id=tokenizer.eos_token_id,
    max_length=250,
)

# Extract and print only the generated text (after [/INST])
generated_text = sequences[0]['generated_text']
start_index = generated_text.find('[/INST]')
if start_index != -1:
    print(generated_text[start_index + len('[/INST]'):].strip())
else:
    print(generated_text)