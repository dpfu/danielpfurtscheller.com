.PHONY: all build server clean test xmas2026

all: build

build:
	rm -rf public
	hugo --gc --minify --cleanDestinationDir
	$(MAKE) xmas2026

# Independent interactive release. Keep Hugo's no-JavaScript checks intact.
xmas2026:
	mkdir -p public/xmas2026/media
	cp microsites/xmas2026/index.html microsites/xmas2026/videos.json public/xmas2026/
	cp microsites/xmas2026/media/*.webp microsites/xmas2026/media/vorschau.jpg public/xmas2026/media/

server:
	hugo server --bind 127.0.0.1 --port 1313 --disableFastRender

clean:
	rm -rf public

test:
	rm -rf public
	ruby scripts/check_content.rb
	hugo --gc --minify --cleanDestinationDir --printPathWarnings --printUnusedTemplates --panicOnWarning
	ruby scripts/check_no_javascript.rb
	ruby scripts/check_rendered_site.rb
	$(MAKE) xmas2026
	ruby scripts/check_xmas2026.rb
	git diff --check
