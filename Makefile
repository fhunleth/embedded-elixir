all:
	@echo "make post - create a new post"
	@echo "make server - run the Hugo development server"
	@echo "make format - format Markdown posts"

server:
	hugo server -D

post:
	hugo new content post/$$(date +%F)-my-new-post.md

format:
	dprint fmt

.PHONY: all server post format
