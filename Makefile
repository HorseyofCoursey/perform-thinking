# Licensed under the MIT License.

COBC = cobc
COBC_FLAGS = -x -O2 -Wall
BUILD_DIR = ./build
MODULES = neural.cob rand.cob
COPYBOOKS = network.cpy logic.cpy

.PHONY : all
all : $(BUILD_DIR)/cobolmain $(BUILD_DIR)/digits $(BUILD_DIR)/review $(BUILD_DIR)/determination semeion.data

$(BUILD_DIR)/cobolmain : main.cob $(MODULES) $(COPYBOOKS)
	mkdir -p $(@D)
	$(COBC) $(COBC_FLAGS) -o $@ main.cob $(MODULES)

$(BUILD_DIR)/digits : digits.cob $(MODULES) $(COPYBOOKS)
	mkdir -p $(@D)
	$(COBC) $(COBC_FLAGS) -o $@ digits.cob $(MODULES)

$(BUILD_DIR)/review : review.cob $(MODULES) $(COPYBOOKS)
	mkdir -p $(@D)
	$(COBC) $(COBC_FLAGS) -o $@ review.cob $(MODULES)

$(BUILD_DIR)/determination : determination.cob $(MODULES) $(COPYBOOKS)
	mkdir -p $(@D)
	$(COBC) $(COBC_FLAGS) -o $@ determination.cob $(MODULES)

semeion.data : semeion.data.bz2
	bunzip2 -c $< > $@

.PHONY : review
review : $(BUILD_DIR)/review
	@$(BUILD_DIR)/review

.PHONY : determination
determination : $(BUILD_DIR)/determination semeion.data
	@$(BUILD_DIR)/determination semeion.data

.PHONY : test
test : all
	bats test.bats

.PHONY : clean
clean :
	-rm -r $(BUILD_DIR) semeion.data
