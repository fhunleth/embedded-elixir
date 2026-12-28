all:
	@echo "make post - create a new post"
	@echo "make server - run the Hugo development server"

server:
	hugo server -D

post:
	hugo new content post/$$(date +%F)-my-new-post.md

.PHONY: all server post
