"""Keep previously published PDF URLs working after adopting manuscript serials."""
import os
from pathlib import Path
from shutil import copyfile

output = Path(os.environ["QUARTO_PROJECT_OUTPUT_DIR"])
for old, serial in (("rhizomide", "Dubium-0002"), ("skepticillin", "Dubium-0003")):
    canonical = output / f"{serial}.pdf"
    if canonical.is_file():
        copyfile(canonical, output / f"{old}.pdf")
