PYTHON ?= python3
TARGET ?= full
.PHONY: doctor help
help:
	@echo "make doctor TARGET=logic|full"
doctor:
	@$(PYTHON) tools/flow/doctor.py --target $(TARGET)
