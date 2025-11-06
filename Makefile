.PHONY: recipes recipe/% fmt

fmt:
	@yamllint recipes/recipes || true

recipes:
	@for file in $$(ls recipes/recipes/*.yaml | grep -v index.yaml); do \
		echo "==> $$file"; \
		./recipes/scripts/build_recipe.sh $$file; \
	done

recipe/%:
	@./recipes/scripts/build_recipe.sh recipes/recipes/$*.yaml
