<div align="center">

# ⚛️ Autonomous Interactive STEM Laboratory
### Next-Generation Computational Notebooks Driven by LLM Co-Pilots, Model Context Protocol (MCP), and 60 FPS D3.js Visualizations

[![Python](https://img.shields.io/badge/Python-3.10%20%7C%203.12%20%7C%203.15-3776AB?logo=python&logoColor=white)](https://python.org)
[![JupyterLab](https://img.shields.io/badge/JupyterLab-4.0%20RTC%20%2B%20Y--Doc-F37626?logo=jupyter&logoColor=white)](https://jupyter.org)
[![Protocol](https://img.shields.io/badge/Model%20Context%20Protocol-MCP%20Enabled-10A37F?logo=anthropic&logoColor=white)](https://modelcontextprotocol.io)
[![Anywidget](https://img.shields.io/badge/Frontend-Anywidget-6366F1?logo=jupyter&logoColor=white)](https://anywidget.dev)
[![D3.js](https://img.shields.io/badge/Visualization-D3.js%20v7-F9A03C?logo=d3.js&logoColor=white)](https://d3js.org)
[![SymPy](https://img.shields.io/badge/Symbolic-SymPy-3B5526?logo=sympy&logoColor=white)](https://sympy.org)
[![NumPy](https://img.shields.io/badge/Numeric-NumPy-013243?logo=numpy&logoColor=white)](https://numpy.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

<p align="center">
  <b>Bridging exact analytical mathematics, real-time reactive simulations, and autonomous AI research agents into a seamless educational and research environment.</b>
</p>

[**Interactive Notebooks**](#-featured-interactive-notebooks) • [**Architecture & Innovations**](#-core-engineering-innovations) • [**Widget Suite**](#-interactive-widget-suite) • [**Quickstart**](#-quickstart--local-setup) • [**Docker**](docs/DOCKER.md) • [**MCP Configuration**](#-llm-agent--mcp-configuration) • [**Technical Skills**](#-technical-competencies-demonstrated)

</div>

---

## 💡 Executive Summary

Traditional scientific computing and STEM education suffer from a fundamental disconnect: mathematical concepts are locked behind dense analytical proofs, static textbook diagrams, and slow, non-reactive plotting libraries. 

This repository introduces an **autonomous, agent-driven interactive computational laboratory**. Built as an integral component of **[Project Cinderblock](https://github.com/project-cinderblock)**, it unifies:
1. **Autonomous AI Co-Pilots via Model Context Protocol (MCP)**: LLMs (Claude Code, OpenCode, Cursor, Antigravity) bi-directionally read, execute, inspect, and manipulate notebook state in real time via `jupyter-mcp-server`.
2. **High-Performance 60 FPS Visualizations**: Exact symbolic solutions computed in Python (**SymPy** / **NumPy**) are synchronized with interactive client-side vector graphics (**D3.js v7** + **Anywidget**).
3. **Resilient Real-Time Collaborative Architecture**: An innovative dual-mode mimebundle engine (`InteractiveAnyWidget`) engineered to overcome JupyterLab's collaborative Y-Doc communication disconnect, enabling zero-comm standalone rendering with full reactive capabilities.
4. **Broad Pedagogical Spectrum**: Spans from foundational calculus and kinematics ($f, f', f'', f'''$) up to graduate-level supersymmetric particle physics and cosmological dark matter Boltzmann solvers.

---

## 🏗️ System Architecture & End-to-End Pipeline

The laboratory operates across a multi-tier pipeline connecting automated physics research, protocol-driven LLM orchestration, and collaborative notebook rendering:

```mermaid
flowchart TB
    subgraph ResearchEngine["1. Theoretical Research Engine (Project Cinderblock)"]
        direction LR
        P["Theoretical Physics Engine<br/><code>project-cinderblock/physicist</code>"] -->|Generates Exact Theoretical Reports| PM["Physics MCP Server<br/><code>physicist-mcp</code>"]
    end

    subgraph AgentCoPilot["2. Autonomous LLM Co-Pilot"]
        direction LR
        PM -->|Domain Context via MCP| LLM["Autonomous AI Agent<br/>(Claude Code / Cursor / OpenCode / Antigravity)"]
        LLM <-->|Bidirectional Tool Protocol| MCP["Jupyter MCP Server<br/><code>jupyter-mcp-server</code>"]
    end

    subgraph NotebookRuntime["3. Collaborative Notebook Laboratory Runtime"]
        direction LR
        MCP <-->|REST API + Y-Doc DB| JLab["JupyterLab RTC Engine<br/><code>@datalayer/jupyter-server-nbmodel</code>"]
        JLab --> PyKernel["Python Kernel<br/>(SymPy Exact Math + NumPy ODEs)"]
        PyKernel --> BaseClass["Dual-Mode Mimebundle Engine<br/><code>InteractiveAnyWidget</code>"]
    end

    subgraph ClientUI["4. Reactive Client-Side Frontend (60 FPS)"]
        direction LR
        BaseClass -->|Base64 ESM Dynamic Mount| D3["D3.js v7 Engine<br/>(ESM via CDN)"]
        D3 --> Controls["Live Controls<br/>(Sliders, Scrubbers, Badges)"]
        D3 --> Visuals["Vector Graphics<br/>(Crosshairs, Tangents, Concentric Detectors)"]
    end

    ResearchEngine --> AgentCoPilot
    AgentCoPilot --> NotebookRuntime
    NotebookRuntime --> ClientUI
```

### The Autonomous Co-Piloting Workflow
1. **Automated Knowledge Synthesis**: Research agents like [`project-cinderblock/physicist`](https://github.com/project-cinderblock/physicist) solve complex field equations, calculate dark matter relic abundances, and assemble peer-reviewed literature into structured reports.
2. **Context Window Delivery via MCP**: The [`project-cinderblock/physicist-mcp`](https://github.com/project-cinderblock/physicist-mcp) server ingests theoretical findings directly into the AI agent's active context.
3. **Interactive Translation & Notebook Steering**: The agent connects to this repository via `jupyter-mcp-server`. It evaluates student notebook cells, executes symbolic derivations, adapts mathematical depth to the user's level, and injects custom 60 FPS D3 widgets dynamically.

---

## ⚡ Core Engineering Innovations

### 1. Solving the JupyterLab RTC / Y-Doc Comm Disconnect
In modern collaborative JupyterLab deployments (`@datalayer/jupyter-server-nbmodel` and `@jupyter/collaboration-extension`), cell execution is processed server-side via REST, persisting state to a collaborative Y-Doc database (`.jupyter_ystore.db`).

* **The Problem**: Standard client-side WebSocket `comm` channels are bypassed. Conventional `ipywidgets` and standard Anywidgets emitting only `application/vnd.jupyter.widget-view+json` fail to resolve their models on the client, degrading into static string representations (`<... object at 0x...>`).
* **The Solution (`InteractiveAnyWidget`)**: We architected a custom dual-mode mimebundle renderer that outputs:
  * `application/vnd.jupyter.widget-view+json` for classic notebook / comm-enabled environments.
  * `text/html` featuring a self-mounting, zero-dependency `<script type="module">` that dynamic-imports companion ESM modules via Base64 (`await import("data:text/javascript;base64,...")`), populating a client-side mock reactive model directly from serialized Python traitlets.
  * `text/plain` as a terminal-safe fallback.

```python
# widgets/__init__.py
class InteractiveAnyWidget(anywidget.AnyWidget):
    """Dual-mode Anywidget supporting both Jupyter comms and zero-comm HTML/JS rendering."""
    def _repr_mimebundle_(self, **kwargs):
        return {
            "text/plain": repr(self),
            "text/html": self._repr_html_(),
            "application/vnd.jupyter.widget-view+json": {
                "version_major": 2, "version_minor": 1, "model_id": self.model_id
            },
        }, {}
```

### 2. Symbolic Math (SymPy) Bound to Instant Client Rendering (D3.js)
Heavy mathematical derivations (analytical differentiation, root finding, polynomial factorization) are handled natively in Python using SymPy. The evaluated states (critical points, inflection points, numerical grids) are synchronized via traitlets to D3.js. Frontend interactions (slider scrubbing, crosshair dragging) update at a buttery **60 FPS** without round-trip latency to the Python kernel.

### 3. Model Context Protocol (MCP) as a First-Class Interface
Rather than treating notebooks as static user files, this repo exposes the entire runtime environment to AI agents via MCP. Agents can inspect execution histories, modify code, run sanity assertions, and visualize data without human intervention.

---

## 📚 Featured Interactive Notebooks

This laboratory provides three fully realized computational notebooks showcasing progressive pedagogical depth:

| Notebook | Domain | Target Audience | Key Capabilities & Highlights |
| :--- | :--- | :--- | :--- |
| [**Calculus & Kinematics**](calculus_derivatives_orders_1_to_3.ipynb)<br/>`calculus_derivatives_orders_1_to_3.ipynb` | Differential Calculus & Classical Mechanics | Undergraduate STEM, AP Physics/Calculus | • 1st-order tangent scrubber & instant velocity readout<br/>• 2nd-order concavity shading with inflection zero-crossings<br/>• 4-panel synchronized crosshair ($f, f', f'', f'''$) with live SymPy parsing |
| [**Dark Matter: Intuitive Explainer**](dark_matter_and_secret_portals_explained.ipynb)<br/>`dark_matter_and_secret_portals_explained.ipynb` | Astrophysics & Dark Sectors | General STEM, Physics Majors | • Galaxy rotation curve with stellar vs. dark halo mass sliders<br/>• "Popcorn" thermal freeze-out & WIMP miracle toy model<br/>• Underground billiard direct detection vs. neutrino fog explorer |
| [**SUSY Dark Matter Portals**](susy_dark_matter_portals_report3.ipynb)<br/>`susy_dark_matter_portals_report3.ipynb` | Supersymmetry & Cosmology | Graduate Students, Particle Physicists | • Co-annihilation Boltzmann solver for mass splitting $\Delta m$<br/>• Vector mediator ($m_{A'}, \epsilon$) collider vs. direct detection bounds<br/>• Concentric LHC displaced vertex detector simulation with geometric acceptance |

---

### Deep Dive: Accessible Explainer vs. Graduate-Level Research

To validate the adaptive capabilities of AI co-pilots, an advanced theoretical report generated by the [`project-cinderblock/physicist`](https://github.com/project-cinderblock/physicist) agent was adapted into **two parallel learning tracks**:

```
                              [Physicist Agent Deep Report]
                                            │
                    ┌───────────────────────┴───────────────────────┐
                    ▼                                               ▼
     [Accessible Explainer Track]                     [Advanced Research Track]
     dark_matter_and_secret_portals_explained.ipynb   susy_dark_matter_portals_report3.ipynb
     ─────────────────────────────────────────────   ───────────────────────────────────────
     • Intuitive analogies (popcorn freeze-out)       • Exact MSSM Lagrangian & Boltzmann ODEs
     • Visual galactic rotation decomposing halos     • Co-annihilation mass degeneracy (Δm)
     • Conceptual parameter space exploration        • Full vector portal parameter space exclusions
     • Macroscopic particle collision analogies      • Multi-layer concentric LHC detector simulation
```

#### Track Comparison Matrix

| Pedagogical Dimension | Accessible Explainer (`dark_matter...explained.ipynb`) | Advanced Theoretical Report (`susy...report3.ipynb`) |
| :--- | :--- | :--- |
| **Mathematical Rigor** | Qualitative scaling laws, asymptotic limits | Exact SymPy differential equations, mixing matrices, cross sections |
| **Cosmological Freeze-Out** | "Sticky popcorn" expansion analogy; sliders for thermal stickiness and early/late decoupling (`FreezeOutWidget`) | Numerical solver for neutralino-chargino co-annihilation $\Omega_\chi h^2$ with relic density bands (`CoAnnihilationWidget`) |
| **Experimental Discovery** | Simplified 2D direct detection reach with Xenon/LZ sensitivities (`DirectDetectionWidget`) | Comprehensive mediator parameter space ($m_{A'}$ vs. $\epsilon$) mapped against BaBar, NA64, LHCb, and LZ limits (`PortalExclusionWidget`) |
| **Collider Signatures** | Conceptual overview of missing transverse energy ($\mathbb{E}_T$) | Multi-tier radial detector tracking displaced dark photon decays $A' \to e^+e^-$ with geometric acceptance calculation (`DisplacedVertexWidget`) |

---

## 🎛️ Interactive Widget Suite

All 9 custom widgets are packaged under `widgets/` with companion D3.js ESM scripts and scoped CSS:

```
widgets/
├── __init__.py                  # Package exports & InteractiveAnyWidget dual-mode base
├── tangent_widget.[js|css]      # Dynamic tangent line, slope monitor, and critical point markers
├── concavity_widget.[js|css]    # Curvature shading (concave up/down) & second derivative analysis
├── analyzer_widget.[js|css]     # 4-panel synchronized multi-order (0 to 3) crosshair & parser
├── galaxy_rotation_widget.[js|css] # Galactic circular velocity curves & dark matter halo decomposition
├── freezeout_widget.[js|css]    # Cosmological relic abundance freeze-out & Planck satellite bounds
├── direct_detection_widget.[js|css]# WIMP-nucleon cross-section limits & solar/atmospheric neutrino fog
├── coannihilation_widget.[js|css] # SUSY neutralino/chargino Boltzmann differential equation solver
├── portal_exclusion_widget.[js|css]# Kinetic mixing vs. dark photon mass parameter space constraints
└── displaced_vertex_widget.[js|css]# Radial LHC detector geometry, decay length, and tracking simulator
```

### Python API Example
```python
from IPython.display import display
from widgets import MultiOrderAnalyzerWidget, GalaxyRotationWidget

# 1. Multi-order calculus analyzer with real-time SymPy parsing
analyzer = MultiOrderAnalyzerWidget(expr_str="x**4 - 4*x**2 + x", x_range=(-2.5, 2.5))
display(analyzer)

# 2. Galaxy rotation curve simulator
galaxy = GalaxyRotationWidget(m_stars=60.0, m_dm=350.0)
display(galaxy)
```

---

## 🚀 Quickstart & Local Setup

### Option 1: Docker Compose (Recommended)
Run the entire laboratory in a persistent container (auto-starts on boot with `restart: unless-stopped`, bind-mounts notebooks and `widgets/` for live editing, and pre-trusts notebooks):

```bash
docker compose up -d --build
docker compose logs -f jupyter
```
Open [http://localhost:3013/lab?token=MY_TOKEN](http://localhost:3013/lab?token=MY_TOKEN) in your browser. See **[`docs/DOCKER.md`](docs/DOCKER.md)** for `.env` configuration, Tailscale access, persistence details, and containerized MCP client setup.

---

### Option 2: Local Virtual Environment

#### 1. Prerequisites
- **Python 3.10+** (tested on 3.10, 3.12, and 3.15)
- Modern web browser (Chrome, Safari, Firefox, Edge)
- Git

#### 2. Installation
```bash
# Clone repository
git clone https://github.com/leouofa/mcp-notebook.git
cd mcp-notebook

# Create and activate virtual environment
python3 -m venv venv
source venv/bin/activate

# Install all dependencies
pip install -r requirements.txt
```

#### 3. Launch the Laboratory
```bash
jupyter lab --port 3013 --IdentityProvider.token MY_TOKEN
```
Open [http://localhost:3013/lab?token=MY_TOKEN](http://localhost:3013/lab?token=MY_TOKEN) in your browser.

> [!TIP]
> **Notebook Trust**: To ensure interactive D3 modules and scripts execute seamlessly on initial load, sign the notebooks:
> ```bash
> ./venv/bin/jupyter trust *.ipynb
> ```

---

## 🤖 LLM Agent & MCP Configuration

Connect your favorite AI coding agent (Claude Code, Cursor, OpenCode, Antigravity) to drive and inspect notebooks in real time. *(If running via Docker Compose without a local `venv`, see [`docs/DOCKER.md`](docs/DOCKER.md#connecting-mcp-clients) for `docker compose exec` configurations.)*

### Option A: Standard MCP Clients (`.mcp.json`)
*Compatible with Claude Code, Cursor, Antigravity, and Claude Desktop.*

Generate `.mcp.json` automatically in your workspace root:
```bash
cat <<EOF > .mcp.json
{
  "mcpServers": {
    "jupyter": {
      "command": "$(pwd)/venv/bin/jupyter-mcp-server",
      "args": ["start"],
      "env": {
        "JUPYTER_URL": "http://localhost:3013",
        "JUPYTER_TOKEN": "MY_TOKEN",
        "ALLOW_IMG_OUTPUT": "true"
      }
    }
  }
}
EOF
```

### Option B: OpenCode Configuration (`opencode.json`)
Create `opencode.json` in your repository root:
```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "jupyter": {
        "type": "local",
        "command": [
          "/ABSOLUTE/PATH/TO/mcp-notebook/venv/bin/jupyter-mcp-server",
          "start"
        ],
        "environment": {
          "JUPYTER_URL": "http://localhost:3013",
          "JUPYTER_TOKEN": "MY_TOKEN",
          "ALLOW_IMG_OUTPUT": "true"
        }
      }
    }
  }
}
```

---

## 💼 Technical Competencies Demonstrated

This project showcases expertise across full-stack engineering, agentic AI architecture, and scientific computing:

* **Agentic Systems & Protocol Design**: Deep experience with the **Model Context Protocol (MCP)**, connecting autonomous LLMs directly to stateful runtime environments, automated tool calling, and human-in-the-loop workflows.
* **Distributed & Real-Time Collaboration**: Navigating complex **JupyterLab RTC / Y-Doc** internals, resolving WebSocket comm limitations through novel mimebundle architectures and Base64 ESM dynamic loading.
* **Modern Frontend Engineering & Data Visualization**: High-performance **D3.js v7** visualizations, SVG vector manipulation, 60 FPS animation loops, responsive layout engineering, and **Anywidget** integration.
* **Scientific Computing & Applied Mathematics**: Analytical symbolic algebra with **SymPy**, fast vectorized numerical operations with **NumPy**, non-linear ODE solving, and translation of graduate-level astrophysics/particle theory into computational code.
* **Developer Experience & Tooling**: Production-ready packaging, clean architecture patterns, automated headless notebook testing via `nbconvert`, and clear architectural documentation.

---

## 🛠️ Contributor & Agent Guidelines

For developers or autonomous agents authoring new interactive simulations, review **[`AGENTS.md`](AGENTS.md)** for:
- Standard widget authoring contracts (Python + ESM JS + Scoped CSS)
- Headless execution and verification workflows
- Strict JupyterLab collaborative runtime guidelines

---

## 📄 License

This project is open-source under the MIT License.
Part of the **[Project Cinderblock](https://github.com/project-cinderblock)** initiative.
