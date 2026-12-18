#####################################################################
#                            Build Stage                            #
#####################################################################
# Official Hugo image (extended, includes git for --enableGitInfo). Pinned:
# hugo 0.168 broke the old PaperMod theme, so Hugo and the theme are now
# bumped deliberately (Renovate PRs) instead of floating on :exts/latest.
FROM ghcr.io/gohugoio/hugo:v0.172.2@sha256:aa7978ae2fee64f9280de889c9a74ad79681e048c0ffdd0f55980375b4588275 AS builder

# The image runs as user hugo; /project is its writable, git-safe workdir.
WORKDIR /project
COPY --chown=hugo:hugo . .

# Build Hugo site
RUN hugo --minify --enableGitInfo

# We use Nginx's default error handling, so no need to ensure 404.html exists

#####################################################################
#                            Final Stage                            #
#####################################################################
FROM nginx:alpine@sha256:25a0ee122bb000ec1286aa01f6dd34c8e01fb1a2c730e723398c513093cdc2c8

# Add extra functionality
RUN apk add --no-cache curl ca-certificates

# We use K8s ConfigMap for Nginx configuration
# No need to copy a config file here

# Copy built site from builder stage
COPY --from=builder /project/public /usr/share/nginx/html

# Default command
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
