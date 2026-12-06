# ki-r-werkstatt: R, tidyverse, Quarto (mit Typst) und der KI-Agent agy
# Basis: rocker/r-ver (Ubuntu 24.04, für Intel/AMD und Apple Silicon)
FROM rocker/r-ver:4.5

# Systempakete: curl für den agy-Installer, git, Schriften für Grafiken
RUN apt-get update && apt-get install -y --no-install-recommends \
        curl ca-certificates git less nano sudo \
        libxml2-dev libfontconfig1-dev libfreetype6-dev libpng-dev \
        libharfbuzz-dev libfribidi-dev libtiff5-dev libjpeg-dev \
        fonts-dejavu \
    && rm -rf /var/lib/apt/lists/*

# Quarto (enthält Typst für PDF-Ausgabe, kein LaTeX nötig)
ENV QUARTO_VERSION=1.9.38
RUN /rocker_scripts/install_quarto.sh ${QUARTO_VERSION}

# R-Pakete aus dem Skript (Teil Datenanalyse) und für VS Code
RUN install2.r --error --skipinstalled --ncpus -1 \
        pacman tidyverse gt rio readxl writexl skimr vcd patchwork \
        GGally ggrepel fivethirtyeight knitr rmarkdown \
        languageserver httpgd jsonlite \
    && rm -rf /tmp/downloaded_packages

# Benutzer "student" (keine Root-Rechte beim Arbeiten)
RUN (userdel -r ubuntu 2>/dev/null || true) && useradd -m -s /bin/bash -u 1000 student && \
    echo "student ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/student

USER student
WORKDIR /home/student

# agy (Antigravity CLI) installieren und in den PATH aufnehmen
RUN curl -fsSL https://antigravity.google/cli/install.sh | bash
ENV PATH="/home/student/.local/bin:${PATH}"

# Startskript für den KI-Agenten (Modell und Denkstufe sparsam voreingestellt)
COPY --chown=student:student ki-start.sh /home/student/.local/bin/ki
RUN chmod +x /home/student/.local/bin/ki
