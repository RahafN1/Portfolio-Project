"""add status to trails (hiker trails wait for approval)

Revision ID: b9e3a6d2c7f4
Revises: a8d2f5c1b9e4
"""
import sqlalchemy as sa
from alembic import op

revision = 'b9e3a6d2c7f4'
down_revision = 'a8d2f5c1b9e4'
branch_labels = None
depends_on = None


def upgrade():
    op.add_column('trails', sa.Column('status', sa.String(10), nullable=False,
                                      server_default='approved'))
    op.create_index('ix_trails_status', 'trails', ['status'])


def downgrade():
    op.drop_index('ix_trails_status', 'trails')
    op.drop_column('trails', 'status')
