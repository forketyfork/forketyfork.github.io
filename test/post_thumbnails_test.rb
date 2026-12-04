# frozen_string_literal: true

# Run with `just test`. Tests use Jekyll from the Nix gem set and Minitest from
# Ruby's bundled gems, so they run without Bundler; stop Jekyll from loading the
# Gemfile on its own.
ENV['JEKYLL_NO_BUNDLER_REQUIRE'] = 'true'

require 'minitest/autorun'
require 'jekyll'
require 'tmpdir'
require 'fileutils'
require 'open3'

require_relative '../jekyll/_plugins/post_thumbnails'

# Builds a throwaway Jekyll site per test, so the plugin runs through the real
# Jekyll generator pipeline with real ImageMagick output.
class PostThumbnailsTest < Minitest::Test
  DEFAULT_IMAGE = '/img/site-card.png'

  def setup
    @root = Dir.mktmpdir('post-thumbnails-test')
    @source = File.join(@root, 'jekyll')
    FileUtils.mkdir_p(File.join(@source, '_posts'))
  end

  def teardown
    FileUtils.rm_rf(@root)
  end

  def test_post_with_own_image_gets_a_webp_thumbnail_of_the_card_size
    write_image('img/covers/cover.jpg', '1200x800')
    write_post('2024-01-01-with-image.md', 'image' => '/img/covers/cover.jpg')

    site = build_site

    post = find_post(site, 'with-image')
    assert_equal '/img/thumbs/covers/cover.webp', post.data['thumbnail']
    output = File.join(site.dest, 'img/thumbs/covers/cover.webp')
    assert File.file?(output), 'thumbnail is written to the site output'
    assert_equal "WEBP #{PostThumbnails::WIDTH}x#{PostThumbnails::HEIGHT}", identify(output)
  end

  def test_post_with_only_the_site_default_image_gets_no_thumbnail
    write_image("#{DEFAULT_IMAGE.delete_prefix('/')}", '800x418')
    write_post('2024-01-02-no-image.md', {})

    site = build_site

    post = find_post(site, 'no-image')
    assert_equal DEFAULT_IMAGE, post.data['image']
    assert_nil post.data['thumbnail']
  end

  def test_image_from_webpack_output_is_resolved
    write_image('dist/img/icon.png', '512x512')
    write_post('2024-01-03-dist-image.md', 'image' => '/img/icon.png')

    site = build_site

    assert_equal '/img/thumbs/icon.webp', find_post(site, 'dist-image').data['thumbnail']
  end

  def test_missing_image_fails_the_build
    write_post('2024-01-04-broken.md', 'image' => '/img/missing.jpg')

    error = assert_raises(Jekyll::Errors::FatalException) { build_site }
    assert_match %r{2024-01-04-broken\.md sets image "/img/missing\.jpg"}, error.message
  end

  def test_thumbnail_is_regenerated_only_when_the_source_changes
    write_image('img/cover.png', '600x600')
    write_post('2024-01-05-cached.md', 'image' => '/img/cover.png')
    build_site
    cached = File.join(@source, '.jekyll-cache/post-thumbnails/img/thumbs/cover.webp')
    first_mtime = File.mtime(cached)

    build_site
    assert_equal first_mtime, File.mtime(cached), 'unchanged source reuses the cached thumbnail'

    File.utime(first_mtime + 60, first_mtime + 60, File.join(@source, 'img/cover.png'))
    build_site
    assert_operator File.mtime(cached), :>, first_mtime, 'newer source regenerates the thumbnail'
  end

  private

  def build_site
    config = Jekyll.configuration(
      'source' => @source,
      'destination' => File.join(@root, '_site'),
      'quiet' => true,
      'defaults' => [{ 'scope' => { 'path' => '' }, 'values' => { 'image' => DEFAULT_IMAGE } }]
    )
    Jekyll::Site.new(config).tap(&:process)
  end

  def write_post(name, front_matter)
    data = { 'title' => name, 'layout' => nil }.merge(front_matter).compact
    File.write(File.join(@source, '_posts', name), "#{data.to_yaml}---\nBody\n")
  end

  def write_image(relative_path, size)
    path = File.join(@source, relative_path)
    FileUtils.mkdir_p(File.dirname(path))
    shell('magick', '-size', size, 'gradient:#3ddbd9-#a78bfa', path)
  end

  def identify(path)
    shell('magick', 'identify', '-format', '%m %wx%h', path)
  end

  def find_post(site, slug)
    site.posts.docs.find { |doc| doc.data['slug'] == slug } || flunk("post #{slug} not found")
  end

  def shell(*command)
    output, status = Open3.capture2e(*command)
    assert status.success?, "#{command.join(' ')} failed: #{output}"
    output
  end
end
