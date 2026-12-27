"""add Google Maps link to trails

Revision ID: e2a5b8d3f1c7
Revises: d1f4a7c2e9b0
"""
import sqlalchemy as sa
from alembic import op

revision = 'e2a5b8d3f1c7'
down_revision = 'd1f4a7c2e9b0'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('trails', sa.Column('mapUrl', sa.String(500), nullable=True))


def downgrade():
    op.drop_column('trails', 'mapUrl')
