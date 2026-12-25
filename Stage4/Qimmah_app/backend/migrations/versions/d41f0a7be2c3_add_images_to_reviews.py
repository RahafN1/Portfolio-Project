"""add images to reviews

Revision ID: d41f0a7be2c3
Revises: cd538f891bcd
Create Date: 2026-12-20 20:30:00

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'd41f0a7be2c3'
down_revision = 'cd538f891bcd'
branch_labels = None
depends_on = None


def upgrade():
    # JSON list of photo URLs stored as text (same as trails.images)
    op.add_column('reviews', sa.Column('images', sa.Text(), nullable=True))


def downgrade():
    op.drop_column('reviews', 'images')
