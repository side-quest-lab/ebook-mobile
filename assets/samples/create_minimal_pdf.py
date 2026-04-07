#!/usr/bin/env python3
"""Create minimal valid PDF files for testing."""

import os

pdf_dir = "assets/samples/pdfs"
os.makedirs(pdf_dir, exist_ok=True)

def create_minimal_pdf(filename, title_text):
    filepath = os.path.join(pdf_dir, filename)

    # A simple valid PDF with basic text
    pdf = f"""%PDF-1.4
1 0 obj
<<
/Type /Catalog
/Pages 2 0 R
>>
endobj
2 0 obj
<<
/Type /Pages
/Kids [3 0 R]
/Count 1
>>
endobj
3 0 obj
<<
/Type /Page
/Parent 2 0 R
/Resources <<
/Font <<
/F1 4 0 R
>>
>>
/MediaBox [0 0 612 792]
/Contents 5 0 R
>>
endobj
4 0 obj
<<
/Type /Font
/Subtype /Type1
/BaseFont /Helvetica
>>
endobj
5 0 obj
<<
/Length 100
>>
stream
BT
/F1 24 Tf
50 700 Td
({title_text}) Tj
/F1 12 Tf
50 650 Td
(Sample PDF for E Library) Tj
50 630 Td
(Development and Testing) Tj
ET
endstream
endobj
xref
0 6
0000000000 65535 f
0000000009 00000 n
0000000058 00000 n
0000000115 00000 n
0000000262 00000 n
0000000347 00000 n
trailer
<<
/Size 6
/Root 1 0 R
>>
startxref
450
%%EOF
"""

    with open(filepath, 'w') as f:
        f.write(pdf)

    print(f"Created: {filepath}")
    return filepath

# Create sample PDFs
create_minimal_pdf("atomic_habits_sample.pdf", "Atomic Habits")
create_minimal_pdf("deep_work_sample.pdf", "Deep Work")
create_minimal_pdf("psychology_of_money_sample.pdf", "Psychology of Money")
create_minimal_pdf("project_hail_mary_sample.pdf", "Project Hail Mary")
create_minimal_pdf("sapiens_sample.pdf", "Sapiens")

print("\n✅ Sample PDFs created successfully!")
