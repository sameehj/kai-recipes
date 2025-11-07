.PHONY: recipes recipe/% fmt

RECIPES := $(filter-out recipes/recipes/index.yaml,$(wildcard recipes/recipes/*.yaml))
SKIP := pixie-tracing parca-agent-cpu-profiler
FILTERED_RECIPES := $(filter-out $(addprefix recipes/recipes/,$(addsuffix .yaml,$(SKIP))),$(RECIPES))

fmt:
	@yamllint recipes/recipes || true

recipes:
	@for file in $(FILTERED_RECIPES); do \
		echo "==> $$file"; \
		./recipes/scripts/build_recipe.sh $$file; \
	done

recipe/%:
	@./recipes/scripts/build_recipe.sh recipes/recipes/$*.yaml
