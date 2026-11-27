"""Smoke check for the compiled article; requires Poppler."""
import re
import subprocess
import sys
from pathlib import Path


def main():
    pdf = Path(sys.argv[1] if len(sys.argv) > 1 else "build/article.pdf")
    if not pdf.is_file() or pdf.read_bytes()[:5] != b"%PDF-":
        raise SystemExit(f"Invalid or missing PDF: {pdf}")
    raw = subprocess.check_output(["pdftotext", "-layout", str(pdf), "-"], text=True)
    text = " ".join(raw.split())
    required = ["Оглавление", "Введение", "Постановка проблемы", "Клиентский рендеринг",
                "Серверный рендеринг", "Статическая генерация", "Инкрементальная статическая регенерация",
                "Частичный пререндеринг", "Измерение производительности", "Заключение", "Список используемой литературы",
                "Рисунок 1", "Рисунок 2", "Рисунок 3", "Таблица 1", "1500 мс", "80 мс",
                "94.67", "Приложение", "18.75", "Puppeteer", "YequalX"]
    missing = [item for item in required if item.casefold() not in text.casefold()]
    if missing:
        raise SystemExit("Missing PDF content: " + ", ".join(missing))
    if re.search(r"\?\?", text):
        raise SystemExit("Unresolved cross-reference (??) detected")
    print(f"OK: {pdf}; all required content markers found.")


if __name__ == "__main__":
    main()
