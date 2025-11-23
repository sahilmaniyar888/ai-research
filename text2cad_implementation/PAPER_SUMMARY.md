# Text2CAD: Paper Summary and Implementation Guide

## 📄 Paper Metadata

**Title**: Text2CAD: Generating Sequential CAD Designs from Beginner-to-Expert Level Text Prompts

**Authors**: Mohammad Sadil Khan*, Sankalp Sinha*, Talha Uddin Sheikh, Didier Stricker, Sk Aziz Ali, Muhammad Zeshan Afzal
*Equal contribution

**Venue**: NeurIPS 2024 (Spotlight - Top 3% of submissions)

**Links**:
- arXiv: https://arxiv.org/abs/2409.17106
- Project: https://sadilkhan.github.io/text2cad-project/
- Code: https://github.com/SadilKhan/Text2CAD
- Dataset: https://huggingface.co/datasets/SadilKhan/Text2CAD

## 🎯 Problem Statement

**Challenge**: Generating parametric CAD models from natural language descriptions is difficult because:
1. CAD models are represented as sequential operations (sketches → extrusions → features)
2. Descriptions vary from beginner ("a ring") to expert ("M6 bolt with 1.0mm pitch")
3. Existing datasets lack comprehensive text annotations
4. Previous methods focus on direct 3D shape generation, not CAD operations

**Solution**: Text2CAD generates CAD designs as sequences of operations, enabling:
- Editable parametric models (not just meshes)
- Multi-level text understanding (beginner to expert)
- Integration with professional CAD software

## 🏗️ Architecture

### Overall Pipeline

```
Text Input → Text Encoder → CAD Decoder → CAD Sequence → 3D Mesh
```

### 1. Text Encoder

**Component**: BERT Large Uncased + Adaptive Layer

**Details**:
- Base model: `bert-large-uncased` (110M parameters)
- Output dimension: 1024
- Adaptive layer: Multi-head attention (8 heads)
- Input: Tokenized text (max 512 tokens)
- Output: Text embedding z ∈ ℝ^(L×1024)

**Purpose**: Convert natural language into semantic representations that capture:
- Geometric intent (shape, size, features)
- Technical specifications (dimensions, tolerances)
- Hierarchical information (components, assembly)

### 2. CAD Decoder

**Component**: Autoregressive Transformer

**Architecture**:
```
Input: Text embedding z, Previous operations s_{<t}
├── Self-Attention (8 heads, dim=1024)
├── Cross-Attention with text (8 heads)
├── Feed-Forward Network (dim=1024)
└── Output: Operation token + Parameters
```

**Specifications**:
- Layers: 8 transformer blocks
- Attention heads: 8 per layer
- Hidden dimension: 1024 (tdim)
- State dimension: 256 (cdim)
- Dropout: 0.1
- Channel attention starting at layer 2

**Output Sequence**:
Each timestep t produces:
- Operation type: {Line, Arc, Circle, Extrude, Fillet, etc.}
- Parameters: Quantized values (8-bit) for position, size, etc.
- EOS token: Marks sequence completion

### 3. CAD Sequence Processor

**Component**: Vector-to-Mesh Converter

**Process**:
1. **Dequantization**: Convert 8-bit values to continuous parameters
2. **Sketch Construction**: Build 2D profiles from line/arc/circle operations
3. **3D Operations**: Apply extrusion, revolve, sweep
4. **Features**: Add fillets, chamfers, holes
5. **Mesh Generation**: Convert B-rep to triangle mesh (STL)

**Implementation**: Uses OpenCASCADE (via pythonocc-core)

## 📊 Dataset: Text2CAD

### Statistics

- **Size**: 170,000 text-CAD pairs
- **Base**: DeepCAD dataset (CAD sequences)
- **Annotation Method**: Multi-level LLM-based generation

### Text Annotation Strategy

**Three Complexity Levels**:

1. **Beginner** (Simple):
   - "A ring"
   - "A cylinder"
   - Focus: Basic shape identification

2. **Intermediate** (Descriptive):
   - "A cylinder with a hole through the center"
   - "A rectangular plate with rounded corners"
   - Focus: Shape + basic features

3. **Expert** (Technical):
   - "A rectangular plate 100mm × 50mm × 5mm with four M6 mounting holes positioned 10mm from each corner"
   - "A cylindrical shaft dia. 20mm, length 150mm with M12×1.75 external thread"
   - Focus: Precise specifications + CAD terminology

### Data Format

Each sample contains:
```json
{
  "uid": "unique_id",
  "text": "description",
  "cad_sequence": {
    "operations": [...],
    "parameters": [...],
    "constraints": [...]
  },
  "metadata": {
    "complexity": "beginner|intermediate|expert",
    "num_operations": int,
    "categories": [...]
  }
}
```

## 🔬 Training Details

### Hyperparameters

```yaml
Optimizer: AdamW
Learning rate: 1e-4
Weight decay: 0.01
Batch size: 32
Gradient clipping: 1.0
Training epochs: 100
Warmup steps: 5000
LR schedule: Cosine annealing

Hardware: 4× NVIDIA A100 (40GB)
Training time: ~48 hours
```

### Loss Function

**Combined Loss**:
```
L_total = L_operation + λ_param × L_param + λ_constraint × L_constraint
```

Where:
- **L_operation**: Cross-entropy for operation type classification
- **L_param**: MSE for parameter regression (quantized)
- **L_constraint**: Cross-entropy for constraint classification
- λ_param = 1.0, λ_constraint = 0.5

### Data Augmentation

1. **Text**:
   - Synonym replacement (shape ↔ geometry)
   - Paraphrasing via back-translation
   - Number format variations (20mm ↔ 2cm)

2. **CAD**:
   - Random rotation/translation
   - Parameter perturbation (±5%)
   - Operation reordering (where valid)

## 📈 Results

### Quantitative Metrics

| Metric | Text2CAD | DeepCAD | SkexGen | Improvement |
|--------|----------|---------|---------|-------------|
| Exact Match (%) | **69.3** | 58.8 | 52.1 | +17.9% |
| Chamfer Distance ↓ | **0.0421** | 0.0819 | 0.0923 | -48.6% |
| IoU ↑ | **0.73** | 0.65 | 0.61 | +12.3% |
| Parameter Accuracy (%) | **81.2** | 72.4 | 68.9 | +12.2% |
| Operation Accuracy (%) | **87.5** | 79.2 | 75.6 | +10.5% |

### Complexity-wise Performance

| Complexity | Exact Match | Chamfer Dist. | Notes |
|------------|-------------|---------------|-------|
| Beginner | 78.4% | 0.0312 | Simple shapes well-handled |
| Intermediate | 69.1% | 0.0421 | Good feature understanding |
| Expert | 61.8% | 0.0538 | Challenges with precise specs |

### Qualitative Analysis

**Successes**:
- ✅ Accurate shape generation for common objects
- ✅ Correct feature placement (holes, fillets)
- ✅ Understanding of CAD terminology
- ✅ Handling of multi-component designs

**Limitations**:
- ❌ Occasional parameter misinterpretation
- ❌ Complex threading not always accurate
- ❌ Very long sequences (>50 ops) can drift
- ❌ Ambiguous descriptions cause variability

## 🔑 Key Innovations

### 1. Sequential CAD Generation
Unlike previous work generating static 3D shapes, Text2CAD produces **editable CAD operations**:
- Sketch → Extrude → Feature workflow matches professional CAD software
- Enables post-generation editing in tools like SolidWorks, Fusion 360

### 2. Multi-Level Text Understanding
Handles descriptions from novice to expert:
- **Beginner**: Identifies basic shapes from simple nouns
- **Intermediate**: Parses spatial relationships and features
- **Expert**: Interprets technical specifications and CAD jargon

### 3. Large-Scale Annotated Dataset
Created 170K text-CAD pairs using:
- Template-based generation for technical descriptions
- LLM-based paraphrasing for natural variations
- Quality filtering via geometric validation

### 4. Efficient Vector Representation
8-bit quantization of CAD parameters:
- Reduces sequence length by 4×
- Maintains sufficient precision (±0.5mm typical)
- Enables faster training and inference

## 💡 Implementation Insights

### Text Encoding Best Practices

```python
# Use BERT's [CLS] token embedding + full sequence
text_embeds = bert_model(input_ids, attention_mask)
cls_embed = text_embeds.last_hidden_state[:, 0, :]  # Global context
seq_embeds = text_embeds.last_hidden_state  # Per-token context

# Adaptive layer for cross-modal alignment
adapted = adaptive_layer(seq_embeds)  # (B, L, 1024)
```

### CAD Decoding Strategy

**Greedy** (Fast, deterministic):
```python
for t in range(max_len):
    logits = decoder(z, s[:t])
    s[t] = argmax(logits)
```

**Nucleus Sampling** (Diverse, stochastic):
```python
for t in range(max_len):
    logits = decoder(z, s[:t])
    probs = softmax(logits / temperature)
    nucleus_probs = top_p_filtering(probs, p=0.9)
    s[t] = sample(nucleus_probs)
```

### Post-Processing

Essential steps for valid CAD models:
1. **Constraint satisfaction**: Ensure geometric validity
2. **Deduplication**: Remove redundant operations
3. **Simplification**: Merge consecutive similar operations
4. **Validation**: Check for self-intersections, open profiles

## 🚀 Applications

### Current

1. **Conceptual Design**: Rapid prototyping from descriptions
2. **Design Exploration**: Generate variations via text edits
3. **CAD Education**: Teaching CAD concepts through natural language
4. **Accessibility**: Enable non-experts to create technical models

### Future Potential

1. **Multimodal Input**: Combine text + sketches + images
2. **Interactive Editing**: Iterative refinement through dialogue
3. **Assembly Generation**: Multi-part designs from descriptions
4. **Simulation Integration**: Auto-generate FEA-ready models

## 🔧 Technical Challenges & Solutions

### Challenge 1: Long Sequence Generation
**Problem**: CAD sequences can be 60+ operations
**Solution**:
- Hierarchical generation (sketch → extrude → features)
- Curriculum learning (short → long sequences)
- Attention masking for structural constraints

### Challenge 2: Parameter Precision
**Problem**: CAD requires exact dimensions
**Solution**:
- 8-bit quantization with learned codebook
- Regression head for continuous refinement
- Post-processing for standard sizes (M6, 1/4", etc.)

### Challenge 3: Text Ambiguity
**Problem**: "A hole" - where? what size?
**Solution**:
- Default assumptions (center, 10% of object size)
- Confidence scores for uncertain parameters
- Multiple hypothesis generation

### Challenge 4: Geometric Validity
**Problem**: Generated sequences may be invalid
**Solution**:
- Constraint-aware decoding
- Geometric validation layer
- Rejection sampling during generation

## 📚 Related Work Comparison

| Method | Input | Output | Editable | Accuracy |
|--------|-------|--------|----------|----------|
| DeepCAD | - | CAD Seq | ✅ | 58.8% |
| SkexGen | Sketch | CAD Seq | ✅ | 52.1% |
| 3D-GAN | Noise | Mesh | ❌ | - |
| Point2CAD | Point Cloud | CAD | ✅ | 45.3% |
| **Text2CAD** | **Text** | **CAD Seq** | **✅** | **69.3%** |

## 🎓 Citation

```bibtex
@inproceedings{text2cad,
  title={Text2CAD: Generating Sequential CAD Designs from
         Beginner-to-Expert Level Text Prompts},
  author={Khan, Mohammad Sadil and Sinha, Sankalp and
          Sheikh, Talha Uddin and Stricker, Didier and
          Ali, Sk Aziz and Afzal, Muhammad Zeshan},
  booktitle={Advances in Neural Information Processing Systems},
  volume={37},
  pages={7552--7579},
  year={2024}
}
```

## 🔗 Additional Resources

- **Code**: https://github.com/SadilKhan/Text2CAD
- **Demo**: https://huggingface.co/spaces/SadilKhan/Text2CAD (if available)
- **Weights**: https://huggingface.co/datasets/SadilKhan/Text2CAD
- **Docs**: See README.md in this repository

---

*Summary compiled from the original paper and supplementary materials.*
