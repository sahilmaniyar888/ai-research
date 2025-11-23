# Text2CAD Implementation - Project Index

## 📂 Project Structure

```
text2cad_implementation/
├── README.md                  # Main documentation
├── PAPER_SUMMARY.md          # Detailed paper analysis
├── INDEX.md                  # This file - project navigation
├── setup.sh                  # Automated setup script
├── requirements.txt          # Python dependencies
│
├── simple_cad_demo.py        # Simplified demo application
│
├── Text2CAD/                 # Full implementation (cloned)
│   ├── App/                  # Web interface
│   │   └── app.py           # Gradio application
│   ├── Cad_VLM/             # Model implementation
│   │   ├── models/          # Neural network modules
│   │   ├── config/          # Configuration files
│   │   ├── train.py         # Training script
│   │   └── test.py          # Inference script
│   ├── CadSeqProc/          # CAD processing
│   │   ├── cad_sequence.py  # CAD representation
│   │   └── json2vec.py      # Data preprocessing
│   ├── Evaluation/          # Metrics
│   │   └── eval_seq.py      # Evaluation script
│   └── environment.yml      # Conda environment
│
└── output/                   # Generated CAD models
    └── (STL files)
```

## 📝 File Descriptions

### Documentation

#### README.md
- **Purpose**: Main project documentation
- **Contents**:
  - Project overview and architecture
  - Installation instructions
  - Usage examples (API and web interface)
  - Performance metrics
  - Citation information

#### PAPER_SUMMARY.md
- **Purpose**: Detailed paper analysis
- **Contents**:
  - Problem statement and motivation
  - Architecture deep dive
  - Dataset details
  - Training methodology
  - Results and evaluation
  - Key innovations
  - Implementation insights

#### INDEX.md (this file)
- **Purpose**: Project navigation guide
- **Contents**:
  - Directory structure
  - File descriptions
  - Quick start guide
  - Common tasks

### Setup Files

#### setup.sh
- **Purpose**: Automated installation
- **Usage**: `bash setup.sh`
- **What it does**:
  1. Checks Python version
  2. Creates virtual environment
  3. Installs dependencies
  4. Provides next steps

#### requirements.txt
- **Purpose**: Python dependencies
- **Key packages**:
  - torch, torchvision (deep learning)
  - transformers (BERT model)
  - gradio (web interface)
  - trimesh (3D processing)
  - See file for complete list

### Application Files

#### simple_cad_demo.py
- **Purpose**: Simplified demonstration
- **Features**:
  - Basic shape generation (cube, cylinder, sphere, ring, cone)
  - Gradio web interface
  - Text parsing and mesh export
- **Usage**: `python3 simple_cad_demo.py`
- **Note**: Uses simplified geometry, not full Text2CAD model

### Text2CAD Directory

#### App/app.py
- **Purpose**: Full Text2CAD web interface
- **Features**:
  - BERT-based text encoding
  - Transformer CAD decoding
  - 3D visualization
  - STL export
- **Requirements**: Pretrained model weights
- **Usage**: `cd App && gradio app.py`

#### Cad_VLM/
- **models/**: Neural network implementations
  - `text2cad.py`: Main model class
  - `text_encoder.py`: BERT encoder
  - `cad_decoder.py`: Transformer decoder
- **config/**: YAML configuration files
  - `trainer.yaml`: Training settings
  - `inference.yaml`: Test dataset inference
  - `inference_user_input.yaml`: Custom text inference
- **train.py**: Training script
- **test.py**: Evaluation script

#### CadSeqProc/
- **cad_sequence.py**: CAD sequence representation and processing
- **json2vec.py**: Convert DeepCAD JSON to vector format
- **utility/macro.py**: Constants and parameters

#### Evaluation/
- **eval_seq.py**: Compute metrics (Chamfer distance, IoU, accuracy)

## 🚀 Quick Start Guide

### Option 1: Simplified Demo (Fastest)

```bash
# Install dependencies
pip install gradio trimesh

# Run demo
python3 simple_cad_demo.py

# Open browser to http://localhost:7860
```

**Capabilities**:
- Basic shape generation
- Immediate results
- No model weights needed

**Limitations**:
- Simple keyword matching (not ML-based)
- Limited to 5 basic shapes
- No technical specifications support

### Option 2: Full Text2CAD Model

```bash
# Setup environment
bash setup.sh
source venv/bin/activate

# Download model weights (manual or via script)
# See README.md for download instructions

# Configure paths in Text2CAD/Cad_VLM/config/inference_user_input.yaml

# Run full demo
cd Text2CAD/App
gradio app.py
```

**Capabilities**:
- Full BERT+Transformer model
- Complex CAD generation
- Technical specifications
- Expert-level prompts

**Requirements**:
- ~5GB model weights
- 8GB+ RAM
- GPU recommended

## 📋 Common Tasks

### Generate CAD from Text (Simple Demo)

```bash
python3 simple_cad_demo.py
# Then use web interface at localhost:7860
```

### Generate CAD from Text (Full Model)

```python
cd Text2CAD/Cad_VLM
python3 test_user_input.py \
  --config_path config/inference_user_input.yaml \
  --prompt "A cylindrical shaft with M12 thread"
```

### Train Custom Model

```bash
cd Text2CAD/Cad_VLM

# 1. Prepare data (see README.md)
# 2. Update config/trainer.yaml with paths
# 3. Run training

python3 train.py --config_path config/trainer.yaml
```

### Evaluate on Test Set

```bash
cd Text2CAD/Cad_VLM
python3 test.py --config_path config/inference.yaml

cd ../Evaluation
python3 eval_seq.py --input_path ../Cad_VLM/output/results.pkl
```

### Export Generated Model

Models are automatically saved as STL files in:
- Simple demo: `output/generated_model.stl`
- Full model: `Text2CAD/App/output/output.stl`

Import into CAD software:
- FreeCAD, Fusion 360, SolidWorks, etc.
- 3D printing slicers (Cura, PrusaSlicer)

## 🔧 Configuration

### Simple Demo Configuration

Edit `simple_cad_demo.py`:
```python
demo.launch(
    server_name="0.0.0.0",  # Allow external access
    server_port=7860,        # Port number
    share=False,             # Set True for public URL
)
```

### Full Model Configuration

Edit `Text2CAD/Cad_VLM/config/inference_user_input.yaml`:
```yaml
text_encoder:
  text_embedder:
    cache_dir: "./cache"  # BERT model cache

test:
  checkpoint_path: "./models/Text2CAD_1.0.pth"  # Model weights
  log_dir: "./logs"  # Output directory
```

## 📊 Testing

### Test Simple Demo

```bash
python3 -c "
from simple_cad_demo import generator
result = generator.generate('A cube')
print(f'Generated: {result}')
"
```

### Test Full Model

```bash
cd Text2CAD/Cad_VLM
python3 -c "
import yaml
from models.text2cad import Text2CAD

config = yaml.safe_load(open('config/inference_user_input.yaml'))
print('Config loaded successfully')
"
```

## 🐛 Troubleshooting

### Issue: "Module not found"

**Solution**: Ensure virtual environment is activated
```bash
source venv/bin/activate
pip install -r requirements.txt
```

### Issue: "CUDA out of memory"

**Solution**: Reduce batch size or use CPU
```yaml
# In config files
test:
  batch_size: 1  # Reduce from default
device: "cpu"    # Force CPU if needed
```

### Issue: "Model weights not found"

**Solution**: Download from HuggingFace
```bash
# Manual: Visit HuggingFace repository
# Or use Python:
python3 -c "
from huggingface_hub import hf_hub_download
hf_hub_download(
    repo_id='SadilKhan/Text2CAD',
    filename='text2cad_v1.0/Text2CAD_1.0.pth',
    repo_type='dataset',
    local_dir='./models'
)
"
```

### Issue: "Gradio interface not loading"

**Solution**: Check firewall and port availability
```bash
# Check if port 7860 is in use
lsof -i :7860

# Use different port
gradio app.py --server-port 8080
```

## 📚 Additional Resources

### Paper & Research
- arXiv: https://arxiv.org/abs/2409.17106
- Project Page: https://sadilkhan.github.io/text2cad-project/
- NeurIPS 2024: https://proceedings.neurips.cc/paper_files/paper/2024/hash/0e5b96f97c1813bb75f6c28532c2ecc7-Abstract-Conference.html

### Code & Data
- GitHub: https://github.com/SadilKhan/Text2CAD
- HuggingFace Dataset: https://huggingface.co/datasets/SadilKhan/Text2CAD
- Model Weights: https://huggingface.co/datasets/SadilKhan/Text2CAD/tree/main/text2cad_v1.0

### Related Projects
- DeepCAD: https://github.com/ChrisWu1997/DeepCAD
- SkexGen: https://samxuxiang.github.io/skexgen/
- CAD-Coder: https://github.com/anniedoris/CAD-Coder

## 🎯 Next Steps

1. **For Beginners**: Start with simple_cad_demo.py
2. **For Developers**: Explore Text2CAD codebase
3. **For Researchers**: Read PAPER_SUMMARY.md
4. **For Production**: Train custom model on your data

## 📧 Support

For issues or questions:
- Check troubleshooting section above
- Review README.md and PAPER_SUMMARY.md
- Consult original repository: https://github.com/SadilKhan/Text2CAD

---

*Last updated: 2025-11-23*
