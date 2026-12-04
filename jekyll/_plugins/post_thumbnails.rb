# frozen_string_literal: true

require 'fileutils'
require 'open3'

# Generates small WebP thumbnails for the post cards on list pages.
#
# A post gets a thumbnail when its own front matter sets `image` (the site-wide
# default card image does not count). The thumbnail URL is exposed to templates
# as `post.thumbnail`. Thumbnails are built with ImageMagick into the Jekyll
# cache and are regenerated only when the source image is newer, so they are
# never committed and cannot drift from the cover images.
module PostThumbnails
  # Twice the size of the card's thumbnail slot, for high-DPI screens.
  WIDTH = 400
  HEIGHT = 260
  QUALITY = 78
  URL_PREFIX = '/img/thumbs'

  class Generator < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      cache_root = site.in_source_dir(site.config['cache_dir'], 'post-thumbnails')
      register_files = default_language_build?(site)

      site.posts.docs.each do |post|
        image = post.data['image']
        next if image.nil? || image == default_image(site, post)

        source = resolve_source(site, image, post)
        thumb_url = thumbnail_url(image)
        target = File.join(cache_root, thumb_url)
        render(source, target) if stale?(source, target)

        post.data['thumbnail'] = thumb_url
        next unless register_files

        site.static_files << Jekyll::StaticFile.new(
          site, cache_root, File.dirname(thumb_url).delete_prefix('/'), File.basename(thumb_url)
        )
      end
    end

    private

    # Polyglot builds every language into its own subdirectory; thumbnails live
    # under the non-localized /img path, so only the default build writes them.
    def default_language_build?(site)
      !site.respond_to?(:active_lang) || site.active_lang == site.default_lang
    end

    def default_image(site, post)
      site.frontmatter_defaults.find(post.relative_path, :posts, 'image')
    end

    def thumbnail_url(image)
      relative = image.delete_prefix('/img/')
      "#{URL_PREFIX}/#{relative.sub(/\.[^.\/]+\z/, '')}.webp"
    end

    # Images live either in the Jekyll source or in the webpack output
    # (jekyll/dist), which is copied over the site after the build.
    def resolve_source(site, image, post)
      candidates = [site.source, File.join(site.source, 'dist')].map { |base| File.join(base, image) }
      found = candidates.find { |path| File.file?(path) }
      return found if found

      raise Jekyll::Errors::FatalException,
            "Post #{post.relative_path} sets image #{image.inspect}, but no such file exists " \
            "(looked in: #{candidates.join(', ')}). Run `just build` if the image comes from the root img/ folder."
    end

    def stale?(source, target)
      !File.exist?(target) || File.mtime(target) < File.mtime(source)
    end

    def render(source, target)
      FileUtils.mkdir_p(File.dirname(target))
      # Write to a temporary file first: Polyglot may build languages in parallel.
      tmp = "#{target}.#{Process.pid}.tmp.webp"
      command = [
        'magick', "#{source}[0]", '-auto-orient',
        '-thumbnail', "#{WIDTH}x#{HEIGHT}^", '-gravity', 'center', '-extent', "#{WIDTH}x#{HEIGHT}",
        '-strip', '-quality', QUALITY.to_s, tmp
      ]
      output, status = run(command)
      unless status.success?
        FileUtils.rm_f(tmp)
        raise Jekyll::Errors::FatalException, "Thumbnail generation failed for #{source}: #{output}"
      end
      File.rename(tmp, target)
    end

    def run(command)
      Open3.capture2e(*command)
    rescue Errno::ENOENT
      raise Jekyll::Errors::FatalException,
            'Thumbnail generation needs ImageMagick (`magick`), which the Nix dev shell provides.'
    end
  end
end
