#!/usr/bin/env python3
"""Script to create sample PDF and audio files for development."""

from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, PageBreak
from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
import os

# Create samples directory
samples_dir = "assets/samples"
pdf_dir = os.path.join(samples_dir, "pdfs")
audio_dir = os.path.join(samples_dir, "audio")

os.makedirs(pdf_dir, exist_ok=True)
os.makedirs(audio_dir, exist_ok=True)

# ============================================
# Create Sample PDFs
# ============================================

def create_sample_pdf(filename, title, author, content):
    """Create a sample PDF file with realistic content."""
    filepath = os.path.join(pdf_dir, filename)
    doc = SimpleDocTemplate(filepath, pagesize=letter)
    styles = getSampleStyleSheet()
    story = []

    # Title
    title_style = styles['Title']
    title_style.alignment = TA_CENTER
    story.append(Paragraph(title, title_style))
    story.append(Spacer(1, 0.3 * inch))

    # Author
    author_style = styles['Normal']
    author_style.alignment = TA_CENTER
    author_style.fontSize = 14
    story.append(Paragraph(f"By {author}", author_style))
    story.append(Spacer(1, 0.5 * inch))

    # Content
    body_style = styles['BodyText']
    body_style.alignment = TA_JUSTIFY
    body_style.fontSize = 11

    for paragraph in content:
        story.append(Paragraph(paragraph, body_style))
        story.append(Spacer(1, 0.2 * inch))

    doc.build(story)
    print(f"Created: {filepath}")
    return filepath

# PDF 1: Atomic Habits - Sample Chapters
atomic_habits_content = [
    "<b>Chapter 1: The Fundamentals</b>",
    "Why tiny changes make a big difference. The fate of British Cycling and the 1% margin for improvement. "
    "Aggregating marginal gains. The difference a tiny improvement can make over time is massive. "
    "Habits are the compound interest of self-improvement.",

    "Your habits are how you embody your identity. Every action you take is a vote for the type of person you wish to become. "
    "True behavior change is identity change. Your identity emerges from your habits. "
    "The more you repeat a behavior, the more you reinforce the identity associated with that behavior.",

    "<b>Chapter 2: Building Better Habits</b>",
    "The four laws of behavior change are a simple set of rules we can use to build better habits. "
    "They are (1) make it obvious, (2) make it attractive, (3) make it easy, and (4) make it satisfying.",

    "Many people think they lack motivation when what they really lack is clarity. "
    "Give your habits a time and place. The Implementation Intention formula is: "
    "I will [BEHAVIOR] at [TIME] in [LOCATION].",

    "<b>Chapter 3: Environment Design</b></b>",
    "Environment design is the best way to make good habits inevitable and bad habits impossible. "
    "Motivation is overrated. Environment often matters more. Create an environment where doing the right thing is as easy as possible.",

    "The most powerful sensory ability in humans is vision. Therefore, a small change in what you see can lead to a big shift in what you do. "
    "If you want to practice guitar, place the guitar stand in the middle of the living room.",
]

create_sample_pdf(
    "atomic_habits_sample.pdf",
    "Atomic Habits: An Easy & Proven Way to Build Good Habits & Break Bad Ones",
    "James Clear",
    atomic_habits_content
)

# PDF 2: Deep Work - Sample
deep_work_content = [
    "<b>Introduction: A Deep Life</b>",
    "Deep work is necessary to wring every last drop of value out of your current intellectual capacity. "
    "We now know that high-skilled work requires complex brain processing. In order to do this type of work, you must focus without distraction.",

    "To succeed, you have to produce the absolute best stuff you're capable of producing. "
    "This task is deep work. It's complicated and it drains your energy. To do it well requires your full attention.",

    "<b>Rule 1: Work Deeply</b>",
    "To build your deep work muscles, you must establish rituals and routines. The key is to be deliberate. "
    "Don't just stop shallow work and then immediately try to start deep work.",

    "There are different philosophies for scheduling deep work. The monastic philosophy eliminates all shallow obligations. "
    "The bimodal philosophy divides your time into distinct blocks. The rhythmic philosophy establishes a simple daily habit.",
]

create_sample_pdf(
    "deep_work_sample.pdf",
    "Deep Work: Rules for Focused Success in a Distracted World",
    "Cal Newport",
    deep_work_content
)

# PDF 3: Psychology of Money - Sample
money_content = [
    "<b>Introduction: The Greatest Show on Earth</b>",
    "Your personal experiences make up maybe 0.00000001% of what's happened in the world but they shape maybe 80% of how you think the world works. "
    "We're all playing a role in a play we didn't write, in a theater we didn't build.",

    "Financial outcomes are driven by your behavior. And your behavior is driven by your psychology, your experiences, and your personal history. "
    "Doing well with money has a little to do with how smart you are and a lot to do with how you behave.",

    "<b>Chapter 1: No One's Crazy</b>",
    "Your view of money is shaped by your personal history. Your personal history is unique to you. "
    "So your view of money is unique to you. That's why we all have different opinions about money.",
]

create_sample_pdf(
    "psychology_of_money_sample.pdf",
    "The Psychology of Money: Timeless Lessons on Wealth, Greed, and Happiness",
    "Morgan Housel",
    money_content
)

print("\n✅ Sample PDFs created successfully!")
print(f"Location: {os.path.abspath(pdf_dir)}")
