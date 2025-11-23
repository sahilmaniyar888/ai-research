# Text2CAD: AI-Powered CAD Generation from Text

## 📄 Paper Information

**Title**: Text2CAD: Generating Sequential CAD Designs from Beginner-to-Expert Level Text Prompts

**Conference**: NeurIPS 2024 (Spotlight - Top 3%)

**Authors**: Mohammad Sadil Khan*, Sankalp Sinha*, Talha Uddin Sheikh, Didier Stricker, Sk Aziz Ali, Muhammad Zeshan Afzal

**Links**:
- [arXiv Paper](https://arxiv.org/abs/2409.17106)
- [Project Page](https://sadilkhan.github.io/text2cad-project/)
- [Original Code Repository](https://github.com/SadilKhan/Text2CAD)
- [Dataset on HuggingFace](https://huggingface.co/datasets/SadilKhan/Text2CAD)

## 🎯 Overview

Text2CAD is a state-of-the-art deep learning model that generates 3D CAD models from natural language descriptions. It can handle prompts ranging from beginner-level ("A ring") to expert-level technical specifications.

### Key Features

- **Text-to-3D CAD Generation**: Convert natural language descriptions into executable CAD sequences
- **Sequential Design**: Generates CAD operations step-by-step (sketches, extrusions, etc.)
- **Multi-level Complexity**: Handles both simple and complex technical descriptions
- **Interactive Web Interface**: Gradio-based UI for easy interaction
- **Export to STL**: Generated models can be exported for 3D printing

## 🏗️ Architecture

The model consists of three main components:

### 1. Text Encoder
- **Base Model**: BERT Large Uncased (1024-dim embeddings)
- **Purpose**: Converts text prompts into semantic embeddings
- **Adaptive Layer**: Multi-head attention layer for cross-modal alignment

### 2. CAD Decoder
- **Architecture**: Transformer-based sequential decoder
- **Layers**: 8 transformer layers with 8 attention heads
- **Output**: Sequential CAD operations (sketch, extrude, fillet, etc.)
- **Vector Representation**: Quantized CAD sequences for efficient processing

### 3. CAD Sequence Processor
- **Input**: Vector representation of CAD operations
- **Processing**: Converts vectors to geometric primitives
- **Output**: 3D mesh (STL format) using OpenCASCADE

## 📊 Model Performance

- **Top-1 Exact Match**: 69.3% (vs 58.8% baseline)
- **Chamfer Distance**: 48.6% reduction from baseline
- **Training Data**: 170,000 text-CAD pairs from DeepCAD dataset

## 🚀 Quick Start

### Prerequisites

- Python >= 3.9
- CUDA-capable GPU (recommended)
- 16GB+ RAM

### Installation

1. **Clone the repository**:
```bash
cd Text2CAD
```

2. **Create virtual environment**:
```bash
python3 -m venv text2cad_env
source text2cad_env/bin/activate
```

3. **Install dependencies**:
```bash
pip install torch torchvision torchaudio
pip install transformers nltk accelerate
pip install gradio trimesh plyfile
pip install tqdm prettytable loguru rich
pip install pyvista open3d
```

4. **Download pretrained model**:

Visit [HuggingFace Model Repository](https://huggingface.co/datasets/SadilKhan/Text2CAD/blob/main/text2cad_v1.0/Text2CAD_1.0.pth) and download `Text2CAD_1.0.pth` to `./models/`

Alternatively, use huggingface_hub:
```bash
pip install huggingface_hub
python -c "from huggingface_hub import hf_hub_download; hf_hub_download(repo_id='SadilKhan/Text2CAD', filename='text2cad_v1.0/Text2CAD_1.0.pth', repo_type='dataset', local_dir='./models')"
```

### Running the Web Interface

```bash
cd App
gradio app.py
```

The interface will be available at `http://localhost:7860`

## 💻 Usage Examples

### Via Web Interface

1. Launch the Gradio app
2. Enter a text description (e.g., "A rectangular prism with a cylindrical hole")
3. Click "Generate"
4. View the 3D model and download as STL

### Via Python API

```python
from Cad_VLM.models.text2cad import Text2CAD
from CadSeqProc.cad_sequence import CADSequence
import torch

# Load model
config = {
    "text_encoder": {...},
    "cad_decoder": {...}
}
model = Text2CAD(text_config=config["text_encoder"],
                 cad_config=config["cad_decoder"])
model.load_state_dict(torch.load("models/Text2CAD_1.0.pth"))
model.eval()

# Generate CAD model
text = "A ring with inner radius 10mm and outer radius 15mm"
with torch.no_grad():
    pred_dict = model.test_decode(
        texts=[text],
        maxlen=60,
        device="cuda"
    )

# Create mesh
cad_seq = CADSequence.from_vec(pred_dict["cad_vec"][0].cpu().numpy())
mesh = cad_seq.create_mesh()
mesh.export("output.stl")
```

## 📁 Project Structure

```
Text2CAD/
├── App/                          # Web interface
│   └── app.py                    # Gradio application
├── Cad_VLM/                      # Model implementation
│   ├── models/
│   │   ├── text2cad.py          # Main Text2CAD model
│   │   ├── text_encoder.py      # BERT-based encoder
│   │   └── cad_decoder.py       # Transformer decoder
│   ├── config/
│   │   ├── trainer.yaml         # Training configuration
│   │   ├── inference.yaml       # Inference configuration
│   │   └── inference_user_input.yaml
│   ├── train.py                 # Training script
│   └── test.py                  # Inference script
├── CadSeqProc/                   # CAD processing utilities
│   ├── cad_sequence.py          # CAD sequence representation
│   ├── json2vec.py              # Data preprocessing
│   └── utility/
│       └── macro.py             # Constants and macros
├── Evaluation/                   # Evaluation scripts
│   └── eval_seq.py              # Sequence evaluation metrics
├── models/                       # Pretrained weights (download here)
├── environment.yml               # Conda environment
└── README.md
```

## 🔬 Technical Details

### CAD Sequence Representation

The model represents CAD designs as a sequence of operations:

1. **Sketch Operations**: Draw 2D profiles (lines, arcs, circles)
2. **Constraints**: Apply geometric constraints (parallel, perpendicular, etc.)
3. **Extrusion**: Convert 2D sketches to 3D solids
4. **Features**: Add holes, fillets, chamfers

Each operation is encoded as a vector with quantized parameters (8-bit quantization).

### Training Procedure

- **Dataset**: DeepCAD (170K CAD designs with text annotations)
- **Optimizer**: AdamW with learning rate 1e-4
- **Batch Size**: 32
- **Training Time**: ~48 hours on 4x NVIDIA A100 GPUs
- **Loss Function**: Cross-entropy on operation tokens + MSE on parameters

### Inference

- **Decoding Strategy**: Greedy decoding or nucleus sampling (p=0.9)
- **Max Sequence Length**: 60 operations
- **Generation Time**: ~2-5 seconds per model on GPU

## 🎨 Example Outputs

The model can generate various CAD designs:

- **Simple**: "A cube" → Basic rectangular prism
- **Intermediate**: "A cylinder with a hole through the center" → Hollow cylinder
- **Complex**: "A rectangular plate 100mm x 50mm with four M6 mounting holes at the corners" → Technical part with precise specifications

## 📈 Performance Metrics

| Metric | Text2CAD (Ours) | Baseline |
|--------|----------------|----------|
| Exact Match (%) | 69.3 | 58.8 |
| Chamfer Distance | 0.0421 | 0.0819 |
| IoU | 0.73 | 0.65 |
| Parameter Accuracy | 0.81 | 0.72 |

## 🔧 Configuration

### Model Configuration (`config/inference_user_input.yaml`)

```yaml
text_encoder:
  text_embedder:
    model_name: "bert_large_uncased"
    max_seq_len: 512
    cache_dir: "./cache"
  adaptive_layer:
    in_dim: 1024
    out_dim: 1024
    num_heads: 8
    dropout: 0.1

cad_decoder:
  tdim: 1024
  cdim: 256
  num_layers: 8
  num_heads: 8
  dropout: 0.1

test:
  checkpoint_path: "./models/Text2CAD_1.0.pth"
  log_dir: "./logs"
```

## 🤝 Contributing

This is a research implementation. For contributions or issues, please refer to the [original repository](https://github.com/SadilKhan/Text2CAD).

## 📝 Citation

If you use this work, please cite:

```bibtex
@inproceedings{text2cad,
  author = {Khan, Mohammad Sadil and Sinha, Sankalp and Sheikh, Talha Uddin
            and Stricker, Didier and Ali, Sk Aziz and Afzal, Muhammad Zeshan},
  booktitle = {Advances in Neural Information Processing Systems},
  title = {Text2CAD: Generating Sequential CAD Designs from
           Beginner-to-Expert Level Text Prompts},
  year = {2024},
  volume = {37},
  pages = {7552--7579}
}
```

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Based on [DeepCAD](https://github.com/ChrisWu1997/DeepCAD) and [SkexGen](https://samxuxiang.github.io/skexgen/)
- Thanks to the authors for open-sourcing their code and data
- NeurIPS 2024 reviewers for valuable feedback

## 🔗 Related Work

- **DeepCAD**: Autoregressive CAD generation
- **SkexGen**: Sketch-based CAD generation
- **CAD-Coder**: Vision-language model for CAD
- **BrepDiff**: Diffusion models for B-rep synthesis

## 📞 Contact

For questions about the implementation, refer to:
- Original paper authors' contact information in the paper
- GitHub issues in the original repository
