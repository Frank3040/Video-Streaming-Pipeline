-- Create schemas if they don't exist
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS trusted;


-- Drop tables if they exist to ensure clean schema creation
DROP TABLE IF EXISTS raw.series_episodes CASCADE;
DROP TABLE IF EXISTS raw.content_genres CASCADE;
DROP TABLE IF EXISTS raw.series_details CASCADE;
DROP TABLE IF EXISTS raw.movie_details CASCADE;
DROP TABLE IF EXISTS raw.content CASCADE;

-- Create content table
CREATE TABLE IF NOT EXISTS raw.content (
    content_id VARCHAR(50) PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    type VARCHAR(50) NOT NULL CHECK (type IN ('movie', 'series')),
    rating FLOAT CHECK (rating >= 0 AND rating <= 10),
    production_budget DECIMAL(15, 2)
);

-- Create movie_details table
CREATE TABLE IF NOT EXISTS raw.movie_details (
    content_id VARCHAR(50) PRIMARY KEY,
    duration_minutes INT CHECK (duration_minutes > 0),
    release_year INT CHECK (release_year >= 1888),
    views_count BIGINT CHECK (views_count >= 0),
    FOREIGN KEY (content_id) REFERENCES raw.content(content_id) ON DELETE CASCADE
);

-- Create series_details table
CREATE TABLE IF NOT EXISTS raw.series_details (
    content_id VARCHAR(50) PRIMARY KEY,
    seasons INT CHECK (seasons > 0),
    avg_episode_duration INT CHECK (avg_episode_duration > 0),
    total_views BIGINT CHECK (total_views >= 0),
    FOREIGN KEY (content_id) REFERENCES raw.content(content_id) ON DELETE CASCADE
);

-- Create content_genres table
CREATE TABLE IF NOT EXISTS raw.content_genres (
    content_id VARCHAR(50),
    genre VARCHAR(50) NOT NULL,
    PRIMARY KEY (content_id, genre),
    FOREIGN KEY (content_id) REFERENCES raw.content(content_id) ON DELETE CASCADE
);

-- Create series_episodes table
CREATE TABLE IF NOT EXISTS raw.series_episodes (
    content_id VARCHAR(50),
    season INT CHECK (season > 0),
    episode_count INT CHECK (episode_count > 0),
    PRIMARY KEY (content_id, season),
    FOREIGN KEY (content_id) REFERENCES raw.content(content_id) ON DELETE CASCADE
);

-- Create indexes for performance
CREATE INDEX idx_content_type ON raw.content(type);
CREATE INDEX idx_movie_details_release_year ON raw.movie_details(release_year);
CREATE INDEX idx_series_details_seasons ON raw.series_details(seasons);
CREATE INDEX idx_content_genres_genre ON raw.content_genres(genre);
CREATE INDEX idx_series_episodes_season ON raw.series_episodes(season);