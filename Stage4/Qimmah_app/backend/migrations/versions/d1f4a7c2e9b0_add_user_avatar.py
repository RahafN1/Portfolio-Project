"""add avatar to users

Revision ID: d1f4a7c2e9b0
Revises: c9e5a1b3d7f2
"""
import sqlalchemy as sa
from alembic import op

revision = 'd1f4a7c2e9b0'
down_revision = 'c9e5a1b3d7f2'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('users', sa.Column('avatar', sa.String(500), nullable=True))


def downgrade():
    op.drop_column('users', 'avatar')
